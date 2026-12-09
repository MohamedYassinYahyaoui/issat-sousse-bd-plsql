-- ============================================================================
-- ISSAT Sousse - Suite de tests automatises PL/SQL
-- ============================================================================
SET SERVEROUTPUT ON;
WHENEVER SQLERROR EXIT SQL.SQLCODE;

DECLARE
    v_total_h  NUMBER;
    v_nb_s     NUMBER;
    v_dispo    NUMBER;
    v_charge   NUMBER;
    v_eff      NUMBER;
    v_new_id   NUMBER;
    v_err_code NUMBER;
BEGIN
    -- 1. Test des fonctions
    v_total_h := fn_total_heures_module(1);
    IF v_total_h <> 42 THEN
        RAISE_APPLICATION_ERROR(-20901, 'Echec fn_total_heures_module(1): attendu 42, recu ' || v_total_h);
    END IF;

    v_nb_s := fn_nb_seances_groupe(3);
    IF v_nb_s < 1 THEN
        RAISE_APPLICATION_ERROR(-20902, 'Echec fn_nb_seances_groupe(3): attendu >= 1');
    END IF;

    v_dispo := fn_salle_disponible(7, 'LUNDI', 510, 600);
    IF v_dispo <> 1 THEN
        RAISE_APPLICATION_ERROR(-20903, 'Echec fn_salle_disponible: LABO-INFO-1 devrait etre libre LUNDI 08:30');
    END IF;

    v_charge := fn_charge_horaire_ens(1);
    IF v_charge <= 0 THEN
        RAISE_APPLICATION_ERROR(-20904, 'Echec fn_charge_horaire_ens(1)');
    END IF;

    v_eff := fn_effectif_concerne('CM', NULL, 2);
    IF v_eff < 20 THEN
        RAISE_APPLICATION_ERROR(-20905, 'Echec fn_effectif_concerne CM niveau 2');
    END IF;
    DBMS_OUTPUT.PUT_LINE('[OK] 5 Fonctions PL/SQL validees.');

    -- 2. Test des curseurs explicites
    pkg_gestion_enseignements.pr_afficher_charge_ens(1);
    pkg_gestion_enseignements.pr_rapport_effectifs_institut('LIC');
    DBMS_OUTPUT.PUT_LINE('[OK] Procedures avec curseurs explicites validees.');

    -- 3. Test insertion valide via Package
    pkg_gestion_enseignements.pr_ajouter_seance(
        p_id_module => 1, p_type_seance => 'TP', p_id_ens => 1,
        p_id_salle => 8, p_id_groupe => 3, p_id_niveau => NULL,
        p_jour => 'SAMEDI', p_h_debut => 615, p_h_fin => 705, p_id_seance => v_new_id
    );
    DBMS_OUTPUT.PUT_LINE('[OK] Insertion valide reussie (id_seance=' || v_new_id || ').');

    -- 4. Test Conflit Enseignant (-20001)
    BEGIN
        pkg_gestion_enseignements.pr_ajouter_seance(
            1, 'TP', 1, 9, 4, NULL, 'SAMEDI', 615, 705, v_new_id
        );
        RAISE_APPLICATION_ERROR(-20906, 'Conflit enseignant non detecte!');
    EXCEPTION
        WHEN OTHERS THEN
            v_err_code := SQLCODE;
            IF v_err_code <> -20001 THEN RAISE; END IF;
            DBMS_OUTPUT.PUT_LINE('[OK] Trigger conflit enseignant (-20001) bloque correctement.');
    END;

    -- 5. Test Conflit Salle (-20002)
    BEGIN
        pkg_gestion_enseignements.pr_ajouter_seance(
            3, 'TP', 3, 8, 4, NULL, 'SAMEDI', 615, 705, v_new_id
        );
        RAISE_APPLICATION_ERROR(-20907, 'Conflit salle non detecte!');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20002 THEN RAISE; END IF;
            DBMS_OUTPUT.PUT_LINE('[OK] Trigger conflit salle (-20002) bloque correctement.');
    END;

    -- 6. Test Conflit Groupe (-20003)
    BEGIN
        pkg_gestion_enseignements.pr_ajouter_seance(
            3, 'TP', 3, 9, 3, NULL, 'SAMEDI', 615, 705, v_new_id
        );
        RAISE_APPLICATION_ERROR(-20908, 'Conflit groupe non detecte!');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20003 THEN RAISE; END IF;
            DBMS_OUTPUT.PUT_LINE('[OK] Trigger conflit groupe (-20003) bloque correctement.');
    END;

    -- 7. Test Type de salle inadapte (-20005 : TP dans AMPHI-A)
    BEGIN
        pkg_gestion_enseignements.pr_ajouter_seance(
            1, 'TP', 2, 1, 4, NULL, 'SAMEDI', 780, 870, v_new_id
        );
        RAISE_APPLICATION_ERROR(-20909, 'Type de salle inadapte non detecte!');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20005 THEN RAISE; END IF;
            DBMS_OUTPUT.PUT_LINE('[OK] Trigger type de salle (-20005) bloque correctement.');
    END;

    -- 8. Test Capacite insuffisante (-20004 : CM LSI-A2 ~40p dans S-103 30p)
    BEGIN
        pkg_gestion_enseignements.pr_ajouter_seance(
            1, 'CM', 2, 5, NULL, 2, 'SAMEDI', 780, 870, v_new_id
        );
        RAISE_APPLICATION_ERROR(-20910, 'Capacite insuffisante non detectee!');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE <> -20004 THEN RAISE; END IF;
            DBMS_OUTPUT.PUT_LINE('[OK] Trigger capacite (-20004) bloque correctement.');
    END;

    -- 9. Nettoyage de la seance de test
    pkg_gestion_enseignements.pr_supprimer_seance(v_new_id);
    DBMS_OUTPUT.PUT_LINE('[OK] Suppression et audit valides. TOUS LES TESTS ONT REUSSI!');
END;
/
EXIT;
