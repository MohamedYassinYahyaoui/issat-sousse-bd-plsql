-- ============================================================================
-- ISSAT Sousse - Gestion des Enseignements Universitaires
-- Script 03 : Objets PL/SQL (Fonctions, Procedures, Package, Curseurs, Triggers)
-- ============================================================================

SET DEFINE OFF;
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = issat;

-- ----------------------------------------------------------------------------
-- 1. FONCTIONS PL/SQL STANDALONE (5 fonctions)
-- ----------------------------------------------------------------------------

-- F1 : Nombre total d'heures d'un module (CM + TD + TP)
CREATE OR REPLACE FUNCTION fn_total_heures_module(
    p_id_module IN NUMBER
) RETURN NUMBER IS
    v_total NUMBER := 0;
BEGIN
    SELECT vol_cm + vol_td + vol_tp
      INTO v_total
      FROM MODULE
     WHERE id_module = p_id_module;

    RETURN v_total;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN NULL;
END fn_total_heures_module;
/

-- F2 : Nombre de seances hebdomadaires d'un groupe (TD/TP + CM de son niveau)
CREATE OR REPLACE FUNCTION fn_nb_seances_groupe(
    p_id_groupe IN NUMBER
) RETURN NUMBER IS
    v_id_niveau NUMBER;
    v_nb        NUMBER := 0;
BEGIN
    SELECT id_niveau INTO v_id_niveau
      FROM GROUPE
     WHERE id_groupe = p_id_groupe;

    SELECT COUNT(*)
      INTO v_nb
      FROM SEANCE
     WHERE id_groupe = p_id_groupe
        OR (type_seance = 'CM' AND id_niveau = v_id_niveau);

    RETURN v_nb;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END fn_nb_seances_groupe;
/

-- F3 : Verifier si une salle est disponible sur un creneau donne (1 = Libre, 0 = Occupee)
CREATE OR REPLACE FUNCTION fn_salle_disponible(
    p_id_salle      IN NUMBER,
    p_jour          IN VARCHAR2,
    p_h_debut       IN NUMBER,
    p_h_fin         IN NUMBER,
    p_ignore_seance IN NUMBER DEFAULT NULL
) RETURN NUMBER IS
    v_conflits NUMBER := 0;
BEGIN
    SELECT COUNT(*)
      INTO v_conflits
      FROM SEANCE
     WHERE id_salle = p_id_salle
       AND jour_semaine = UPPER(p_jour)
       AND heure_debut < p_h_fin
       AND heure_fin > p_h_debut
       AND (p_ignore_seance IS NULL OR id_seance <> p_ignore_seance);

    IF v_conflits = 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END fn_salle_disponible;
/

-- F4 : Calculer la charge horaire hebdomadaire d'un enseignant (en heures)
CREATE OR REPLACE FUNCTION fn_charge_horaire_ens(
    p_id_ens IN NUMBER
) RETURN NUMBER IS
    v_total_minutes NUMBER := 0;
BEGIN
    SELECT NVL(SUM(heure_fin - heure_debut), 0)
      INTO v_total_minutes
      FROM SEANCE
     WHERE id_ens = p_id_ens;

    RETURN ROUND(v_total_minutes / 60, 2);
END fn_charge_horaire_ens;
/

-- F5 : Effectif concerne par une seance (effectif du groupe pour TD/TP, promotion entiere pour CM)
CREATE OR REPLACE FUNCTION fn_effectif_concerne(
    p_type_seance IN VARCHAR2,
    p_id_groupe   IN NUMBER,
    p_id_niveau   IN NUMBER
) RETURN NUMBER IS
    v_eff_prevu  NUMBER := 0;
    v_eff_reel   NUMBER := 0;
BEGIN
    IF p_type_seance = 'CM' THEN
        SELECT NVL(SUM(g.effectif_prevu), 0)
          INTO v_eff_prevu
          FROM GROUPE g
         WHERE g.id_niveau = p_id_niveau;

        SELECT COUNT(*)
          INTO v_eff_reel
          FROM ETUDIANT e
          JOIN GROUPE g ON e.id_groupe = g.id_groupe
         WHERE g.id_niveau = p_id_niveau
           AND e.statut = 'ACTIF';
    ELSE
        SELECT effectif_prevu
          INTO v_eff_prevu
          FROM GROUPE
         WHERE id_groupe = p_id_groupe;

        SELECT COUNT(*)
          INTO v_eff_reel
          FROM ETUDIANT
         WHERE id_groupe = p_id_groupe
           AND statut = 'ACTIF';
    END IF;

    RETURN GREATEST(v_eff_prevu, v_eff_reel);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
END fn_effectif_concerne;
/

-- ----------------------------------------------------------------------------
-- 2. TRIGGERS PL/SQL (3 triggers : Conflits, Capacite/Type, Audit)
-- ----------------------------------------------------------------------------

-- T1 : Trigger Compose empechant tout conflit d'enseignant, de salle ou de groupe/promotion
CREATE OR REPLACE TRIGGER trg_seance_conflits
FOR INSERT OR UPDATE ON SEANCE
COMPOUND TRIGGER

    TYPE t_seance_rec IS RECORD (
        id_seance    SEANCE.id_seance%TYPE,
        type_seance  SEANCE.type_seance%TYPE,
        id_ens       SEANCE.id_ens%TYPE,
        id_salle     SEANCE.id_salle%TYPE,
        id_groupe    SEANCE.id_groupe%TYPE,
        id_niveau    SEANCE.id_niveau%TYPE,
        jour_semaine SEANCE.jour_semaine%TYPE,
        heure_debut  SEANCE.heure_debut%TYPE,
        heure_fin    SEANCE.heure_fin%TYPE,
        annee_univ   SEANCE.annee_univ%TYPE
    );
    TYPE t_seance_tab IS TABLE OF t_seance_rec INDEX BY PLS_INTEGER;
    g_rows t_seance_tab;

    BEFORE EACH ROW IS
        v_idx PLS_INTEGER := g_rows.COUNT + 1;
    BEGIN
        g_rows(v_idx).id_seance    := :NEW.id_seance;
        g_rows(v_idx).type_seance  := :NEW.type_seance;
        g_rows(v_idx).id_ens       := :NEW.id_ens;
        g_rows(v_idx).id_salle     := :NEW.id_salle;
        g_rows(v_idx).id_groupe    := :NEW.id_groupe;
        g_rows(v_idx).id_niveau    := :NEW.id_niveau;
        g_rows(v_idx).jour_semaine := :NEW.jour_semaine;
        g_rows(v_idx).heure_debut  := :NEW.heure_debut;
        g_rows(v_idx).heure_fin    := :NEW.heure_fin;
        g_rows(v_idx).annee_univ   := :NEW.annee_univ;
    END BEFORE EACH ROW;

    AFTER STATEMENT IS
        v_cnt         NUMBER;
        v_grp_niveau  NUMBER;
    BEGIN
        FOR i IN 1 .. g_rows.COUNT LOOP
            -- 1) Conflit enseignant
            SELECT COUNT(*) INTO v_cnt
              FROM SEANCE s
             WHERE s.id_seance <> g_rows(i).id_seance
               AND s.id_ens = g_rows(i).id_ens
               AND s.jour_semaine = g_rows(i).jour_semaine
               AND s.annee_univ = g_rows(i).annee_univ
               AND s.heure_debut < g_rows(i).heure_fin
               AND s.heure_fin > g_rows(i).heure_debut;
            IF v_cnt > 0 THEN
                RAISE_APPLICATION_ERROR(-20001, 'Conflit enseignant : cet enseignant a deja une seance sur ce creneau.');
            END IF;

            -- 2) Conflit salle (double reservation)
            SELECT COUNT(*) INTO v_cnt
              FROM SEANCE s
             WHERE s.id_seance <> g_rows(i).id_seance
               AND s.id_salle = g_rows(i).id_salle
               AND s.jour_semaine = g_rows(i).jour_semaine
               AND s.annee_univ = g_rows(i).annee_univ
               AND s.heure_debut < g_rows(i).heure_fin
               AND s.heure_fin > g_rows(i).heure_debut;
            IF v_cnt > 0 THEN
                RAISE_APPLICATION_ERROR(-20002, 'Conflit salle : cette salle est deja reservee sur ce creneau.');
            END IF;

            -- 3) Conflit groupe / promotion
            IF g_rows(i).type_seance IN ('TD', 'TP') THEN
                SELECT id_niveau INTO v_grp_niveau
                  FROM GROUPE WHERE id_groupe = g_rows(i).id_groupe;

                SELECT COUNT(*) INTO v_cnt
                  FROM SEANCE s
                 WHERE s.id_seance <> g_rows(i).id_seance
                   AND s.jour_semaine = g_rows(i).jour_semaine
                   AND s.annee_univ = g_rows(i).annee_univ
                   AND s.heure_debut < g_rows(i).heure_fin
                   AND s.heure_fin > g_rows(i).heure_debut
                   AND (
                       s.id_groupe = g_rows(i).id_groupe
                       OR (s.type_seance = 'CM' AND s.id_niveau = v_grp_niveau)
                   );
            ELSE
                SELECT COUNT(*) INTO v_cnt
                  FROM SEANCE s
                  LEFT JOIN GROUPE g ON s.id_groupe = g.id_groupe
                 WHERE s.id_seance <> g_rows(i).id_seance
                   AND s.jour_semaine = g_rows(i).jour_semaine
                   AND s.annee_univ = g_rows(i).annee_univ
                   AND s.heure_debut < g_rows(i).heure_fin
                   AND s.heure_fin > g_rows(i).heure_debut
                   AND (
                       (s.type_seance = 'CM' AND s.id_niveau = g_rows(i).id_niveau)
                       OR (s.type_seance IN ('TD', 'TP') AND g.id_niveau = g_rows(i).id_niveau)
                   );
            END IF;

            IF v_cnt > 0 THEN
                RAISE_APPLICATION_ERROR(-20003, 'Conflit groupe : ce groupe ou cette promotion a deja une seance sur ce creneau.');
            END IF;
        END LOOP;
        g_rows.DELETE;
    END AFTER STATEMENT;
END trg_seance_conflits;
/

-- T2 : Trigger verifiant la capacite de la salle et la coherence type de salle / type de seance
CREATE OR REPLACE TRIGGER trg_seance_capacite_type
BEFORE INSERT OR UPDATE ON SEANCE
FOR EACH ROW
DECLARE
    v_capacite   SALLE.capacite%TYPE;
    v_type_salle SALLE.type_salle%TYPE;
    v_effectif   NUMBER;
BEGIN
    SELECT capacite, type_salle
      INTO v_capacite, v_type_salle
      FROM SALLE
     WHERE id_salle = :NEW.id_salle;

    v_effectif := fn_effectif_concerne(:NEW.type_seance, :NEW.id_groupe, :NEW.id_niveau);

    IF v_capacite < v_effectif THEN
        RAISE_APPLICATION_ERROR(
            -20004,
            'Capacite insuffisante : la salle (' || v_capacite || ' places) est trop petite pour l''effectif (' || v_effectif || ').'
        );
    END IF;

    IF :NEW.type_seance = 'TP' AND v_type_salle NOT IN ('LABO_INFO', 'SALLE_SPEC') THEN
        RAISE_APPLICATION_ERROR(
            -20005,
            'Type de salle inadapte : une seance de TP doit etre planifiee dans un laboratoire ou une salle specialisee.'
        );
    END IF;

    IF :NEW.type_seance = 'CM' AND v_type_salle IN ('LABO_INFO', 'SALLE_SPEC') THEN
        RAISE_APPLICATION_ERROR(
            -20006,
            'Type de salle inadapte : un Cours Magistral (CM) doit avoir lieu en amphitheatre ou salle ordinaire.'
        );
    END IF;
END trg_seance_capacite_type;
/

-- T3 : Trigger d'audit tracant toutes les modifications sur SEANCE
CREATE OR REPLACE TRIGGER trg_seance_audit
AFTER INSERT OR UPDATE OR DELETE ON SEANCE
FOR EACH ROW
BEGIN
    IF INSERTING THEN
        INSERT INTO AUDIT_SEANCE (id_seance, action_type, details)
        VALUES (:NEW.id_seance, 'INSERT',
                'Ajout ' || :NEW.type_seance || ' module=' || :NEW.id_module ||
                ' ens=' || :NEW.id_ens || ' salle=' || :NEW.id_salle ||
                ' jour=' || :NEW.jour_semaine || ' [' || :NEW.heure_debut || '-' || :NEW.heure_fin || ']');
    ELSIF UPDATING THEN
        INSERT INTO AUDIT_SEANCE (id_seance, action_type, details)
        VALUES (:NEW.id_seance, 'UPDATE',
                'MAJ seance=' || :NEW.id_seance || ' -> salle=' || :NEW.id_salle ||
                ' ens=' || :NEW.id_ens || ' jour=' || :NEW.jour_semaine ||
                ' [' || :NEW.heure_debut || '-' || :NEW.heure_fin || ']');
    ELSIF DELETING THEN
        INSERT INTO AUDIT_SEANCE (id_seance, action_type, details)
        VALUES (:OLD.id_seance, 'DELETE',
                'Suppression ' || :OLD.type_seance || ' module=' || :OLD.id_module ||
                ' jour=' || :OLD.jour_semaine);
    END IF;
END trg_seance_audit;
/

-- ----------------------------------------------------------------------------
-- 3. PACKAGE PL/SQL PRINCIPAL + PROCEDURES AVEC CURSEURS EXPLICITES
-- ----------------------------------------------------------------------------

CREATE OR REPLACE PACKAGE pkg_gestion_enseignements AS
    -- Exceptions metier nommees
    e_conflit_enseignant EXCEPTION;
    e_conflit_salle      EXCEPTION;
    e_conflit_groupe     EXCEPTION;
    e_capacite_insuff    EXCEPTION;
    e_salle_inadaptee    EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_conflit_enseignant, -20001);
    PRAGMA EXCEPTION_INIT(e_conflit_salle,      -20002);
    PRAGMA EXCEPTION_INIT(e_conflit_groupe,     -20003);
    PRAGMA EXCEPTION_INIT(e_capacite_insuff,    -20004);
    PRAGMA EXCEPTION_INIT(e_salle_inadaptee,    -20006);

    PROCEDURE pr_ajouter_seance(
        p_id_module   IN  NUMBER,
        p_type_seance IN  VARCHAR2,
        p_id_ens      IN  NUMBER,
        p_id_salle    IN  NUMBER,
        p_id_groupe   IN  NUMBER,
        p_id_niveau   IN  NUMBER,
        p_jour        IN  VARCHAR2,
        p_h_debut     IN  NUMBER,
        p_h_fin       IN  NUMBER,
        p_id_seance   OUT NUMBER
    );

    PROCEDURE pr_modifier_affectation(
        p_id_seance IN NUMBER,
        p_id_salle  IN NUMBER,
        p_id_ens    IN NUMBER
    );

    PROCEDURE pr_supprimer_seance(
        p_id_seance IN NUMBER
    );

    PROCEDURE pr_afficher_charge_ens(
        p_id_ens IN NUMBER
    );

    PROCEDURE pr_rapport_effectifs_institut(
        p_code_cycle IN VARCHAR2 DEFAULT NULL
    );

    PROCEDURE pr_get_salles_libres(
        p_jour    IN  VARCHAR2,
        p_h_debut IN  NUMBER,
        p_h_fin   IN  NUMBER,
        p_cur     OUT SYS_REFCURSOR
    );
END pkg_gestion_enseignements;
/

CREATE OR REPLACE PACKAGE BODY pkg_gestion_enseignements AS

    PROCEDURE pr_ajouter_seance(
        p_id_module   IN  NUMBER,
        p_type_seance IN  VARCHAR2,
        p_id_ens      IN  NUMBER,
        p_id_salle    IN  NUMBER,
        p_id_groupe   IN  NUMBER,
        p_id_niveau   IN  NUMBER,
        p_jour        IN  VARCHAR2,
        p_h_debut     IN  NUMBER,
        p_h_fin       IN  NUMBER,
        p_id_seance   OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO SEANCE (
            id_module, type_seance, id_ens, id_salle,
            id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin
        ) VALUES (
            p_id_module, UPPER(p_type_seance), p_id_ens, p_id_salle,
            CASE WHEN UPPER(p_type_seance) = 'CM' THEN NULL ELSE p_id_groupe END,
            CASE WHEN UPPER(p_type_seance) = 'CM' THEN p_id_niveau ELSE NULL END,
            UPPER(p_jour), p_h_debut, p_h_fin
        ) RETURNING id_seance INTO p_id_seance;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END pr_ajouter_seance;

    PROCEDURE pr_modifier_affectation(
        p_id_seance IN NUMBER,
        p_id_salle  IN NUMBER,
        p_id_ens    IN NUMBER
    ) IS
    BEGIN
        UPDATE SEANCE
           SET id_salle = p_id_salle,
               id_ens   = p_id_ens
         WHERE id_seance = p_id_seance;

        IF SQL%NOTFOUND THEN
            RAISE_APPLICATION_ERROR(-20010, 'Seance introuvable (id=' || p_id_seance || ').');
        END IF;

        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE;
    END pr_modifier_affectation;

    PROCEDURE pr_supprimer_seance(
        p_id_seance IN NUMBER
    ) IS
    BEGIN
        DELETE FROM SEANCE WHERE id_seance = p_id_seance;
        IF SQL%NOTFOUND THEN
            RAISE_APPLICATION_ERROR(-20010, 'Seance introuvable (id=' || p_id_seance || ').');
        END IF;
        COMMIT;
    END pr_supprimer_seance;

    -- Curseur explicite classique (OPEN / FETCH / CLOSE + %NOTFOUND)
    PROCEDURE pr_afficher_charge_ens(
        p_id_ens IN NUMBER
    ) IS
        CURSOR c_seances_ens IS
            SELECT s.jour_semaine, s.type_seance, m.code_mod, m.intitule,
                   sa.code_salle, s.heure_debut, s.heure_fin
              FROM SEANCE s
              JOIN MODULE m ON s.id_module = m.id_module
              JOIN SALLE sa ON s.id_salle  = sa.id_salle
             WHERE s.id_ens = p_id_ens
             ORDER BY s.jour_semaine, s.heure_debut;

        v_rec        c_seances_ens%ROWTYPE;
        v_nom_ens    VARCHAR2(130);
        v_charge     NUMBER;
    BEGIN
        SELECT nom || ' ' || prenom INTO v_nom_ens
          FROM ENSEIGNANT WHERE id_ens = p_id_ens;

        v_charge := fn_charge_horaire_ens(p_id_ens);
        DBMS_OUTPUT.PUT_LINE('=== Charge horaire de : ' || v_nom_ens || ' (' || v_charge || ' h/sem) ===');

        OPEN c_seances_ens;
        LOOP
            FETCH c_seances_ens INTO v_rec;
            EXIT WHEN c_seances_ens%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(
                '  - ' || v_rec.jour_semaine || ' | ' || v_rec.type_seance ||
                ' | ' || v_rec.code_mod || ' (' || v_rec.code_salle || ') : ' ||
                LPAD(TRUNC(v_rec.heure_debut / 60), 2, '0') || ':' || LPAD(MOD(v_rec.heure_debut, 60), 2, '0') ||
                ' - ' ||
                LPAD(TRUNC(v_rec.heure_fin / 60), 2, '0') || ':' || LPAD(MOD(v_rec.heure_fin, 60), 2, '0')
            );
        END LOOP;
        CLOSE c_seances_ens;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            DBMS_OUTPUT.PUT_LINE('Enseignant introuvable.');
    END pr_afficher_charge_ens;

    -- Curseur explicite parametre (rapport des effectifs ISSAT Sousse)
    PROCEDURE pr_rapport_effectifs_institut(
        p_code_cycle IN VARCHAR2 DEFAULT NULL
    ) IS
        CURSOR c_effectifs(cp_cycle VARCHAR2) IS
            SELECT c.libelle_cycle, f.code_filiere, f.nom_filiere,
                   COUNT(DISTINCT n.id_niveau) AS nb_niveaux,
                   COUNT(DISTINCT g.id_groupe) AS nb_groupes,
                   COUNT(e.id_etu)             AS nb_etudiants
              FROM CYCLE c
              JOIN FILIERE f  ON f.id_cycle   = c.id_cycle
              LEFT JOIN NIVEAU n   ON n.id_filiere = f.id_filiere
              LEFT JOIN GROUPE g   ON g.id_niveau  = n.id_niveau
              LEFT JOIN ETUDIANT e ON e.id_groupe  = g.id_groupe AND e.statut = 'ACTIF'
             WHERE cp_cycle IS NULL OR c.code_cycle = UPPER(cp_cycle)
             GROUP BY c.libelle_cycle, f.code_filiere, f.nom_filiere
             ORDER BY c.libelle_cycle, f.code_filiere;

        v_row c_effectifs%ROWTYPE;
    BEGIN
        DBMS_OUTPUT.PUT_LINE('=== Effectifs ISSAT Sousse ===');
        OPEN c_effectifs(p_code_cycle);
        LOOP
            FETCH c_effectifs INTO v_row;
            EXIT WHEN c_effectifs%NOTFOUND;
            DBMS_OUTPUT.PUT_LINE(
                v_row.libelle_cycle || ' | ' || v_row.code_filiere ||
                ' : ' || v_row.nb_etudiants || ' etudiants (' || v_row.nb_groupes || ' groupes)'
            );
        END LOOP;
        CLOSE c_effectifs;
    END pr_rapport_effectifs_institut;

    PROCEDURE pr_get_salles_libres(
        p_jour    IN  VARCHAR2,
        p_h_debut IN  NUMBER,
        p_h_fin   IN  NUMBER,
        p_cur     OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cur FOR
            SELECT id_salle, code_salle, nom_salle, type_salle, capacite, batiment
              FROM SALLE
             WHERE fn_salle_disponible(id_salle, p_jour, p_h_debut, p_h_fin) = 1
             ORDER BY capacite DESC, code_salle;
    END pr_get_salles_libres;

END pkg_gestion_enseignements;
/
