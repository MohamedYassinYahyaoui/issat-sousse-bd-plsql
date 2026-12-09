-- ============================================================================
-- ISSAT Sousse - Gestion des Enseignements Universitaires
-- Script 04 : Vues analytiques et requetes d'exploitation
-- ============================================================================

ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = issat;

-- 1. Vue globale des effectifs de l'institut (personnes = etudiants + enseignants)
CREATE OR REPLACE VIEW v_stats_institut AS
SELECT
    (SELECT COUNT(*) FROM ETUDIANT WHERE statut = 'ACTIF')                         AS total_etudiants,
    (SELECT COUNT(*) FROM ENSEIGNANT)                                              AS total_enseignants,
    (SELECT COUNT(*) FROM ENSEIGNANT WHERE type_ens = 'PERMANENT')                 AS ens_permanents,
    (SELECT COUNT(*) FROM ENSEIGNANT WHERE type_ens = 'VACATAIRE')                 AS ens_vacataires,
    (SELECT COUNT(*) FROM ETUDIANT WHERE statut = 'ACTIF') +
    (SELECT COUNT(*) FROM ENSEIGNANT)                                              AS total_personnes,
    (SELECT COUNT(*) FROM FILIERE)                                                 AS total_filieres,
    (SELECT COUNT(*) FROM GROUPE)                                                  AS total_groupes,
    (SELECT COUNT(*) FROM SALLE)                                                   AS total_salles,
    (SELECT COUNT(*) FROM SEANCE)                                                  AS total_seances
FROM DUAL;

-- 2. Vue des effectifs par Cycle (Licence, Cycle Preparatoire, Cycle Ingenieur, Master)
CREATE OR REPLACE VIEW v_stats_par_cycle AS
SELECT
    c.id_cycle,
    c.code_cycle,
    c.libelle_cycle,
    c.duree_annees,
    COUNT(DISTINCT f.id_filiere) AS nb_filieres,
    COUNT(DISTINCT n.id_niveau)  AS nb_niveaux,
    COUNT(DISTINCT g.id_groupe)  AS nb_groupes,
    COUNT(e.id_etu)              AS nb_etudiants
FROM CYCLE c
LEFT JOIN FILIERE f  ON f.id_cycle   = c.id_cycle
LEFT JOIN NIVEAU n   ON n.id_filiere = f.id_filiere
LEFT JOIN GROUPE g   ON g.id_niveau  = n.id_niveau
LEFT JOIN ETUDIANT e ON e.id_groupe  = g.id_groupe AND e.statut = 'ACTIF'
GROUP BY c.id_cycle, c.code_cycle, c.libelle_cycle, c.duree_annees
ORDER BY c.id_cycle;

-- 3. Vue des effectifs par Filiere / Section
CREATE OR REPLACE VIEW v_stats_par_filiere AS
SELECT
    f.id_filiere,
    f.code_filiere,
    f.nom_filiere,
    f.departement,
    c.code_cycle,
    c.libelle_cycle,
    COUNT(DISTINCT n.id_niveau) AS nb_niveaux,
    COUNT(DISTINCT g.id_groupe) AS nb_groupes,
    COUNT(e.id_etu)             AS nb_etudiants
FROM FILIERE f
JOIN CYCLE c         ON c.id_cycle   = f.id_cycle
LEFT JOIN NIVEAU n   ON n.id_filiere = f.id_filiere
LEFT JOIN GROUPE g   ON g.id_niveau  = n.id_niveau
LEFT JOIN ETUDIANT e ON e.id_groupe  = g.id_groupe AND e.statut = 'ACTIF'
GROUP BY f.id_filiere, f.code_filiere, f.nom_filiere, f.departement, c.code_cycle, c.libelle_cycle
ORDER BY nb_etudiants DESC, f.code_filiere;

-- 4. Vue des effectifs par Niveau et Groupe
CREATE OR REPLACE VIEW v_stats_par_niveau AS
SELECT
    n.id_niveau,
    n.code_niveau,
    n.libelle_niveau,
    f.code_filiere,
    c.libelle_cycle,
    COUNT(DISTINCT g.id_groupe) AS nb_groupes,
    COUNT(e.id_etu)             AS nb_etudiants
FROM NIVEAU n
JOIN FILIERE f       ON f.id_filiere = n.id_filiere
JOIN CYCLE c         ON c.id_cycle   = f.id_cycle
LEFT JOIN GROUPE g   ON g.id_niveau  = n.id_niveau
LEFT JOIN ETUDIANT e ON e.id_groupe  = g.id_groupe AND e.statut = 'ACTIF'
GROUP BY n.id_niveau, n.code_niveau, n.libelle_niveau, f.code_filiere, c.libelle_cycle
ORDER BY c.libelle_cycle, f.code_filiere, n.code_niveau;

-- 5. Vue complete des plannings (utilisee par l'interface PHP et les requetes)
CREATE OR REPLACE VIEW v_planning_complet AS
SELECT
    s.id_seance,
    s.jour_semaine,
    CASE s.jour_semaine
        WHEN 'LUNDI'    THEN 1
        WHEN 'MARDI'    THEN 2
        WHEN 'MERCREDI' THEN 3
        WHEN 'JEUDI'    THEN 4
        WHEN 'VENDREDI' THEN 5
        WHEN 'SAMEDI'   THEN 6
    END AS ordre_jour,
    s.heure_debut,
    s.heure_fin,
    LPAD(TRUNC(s.heure_debut / 60), 2, '0') || ':' || LPAD(MOD(s.heure_debut, 60), 2, '0') AS heure_debut_fmt,
    LPAD(TRUNC(s.heure_fin / 60), 2, '0')   || ':' || LPAD(MOD(s.heure_fin, 60), 2, '0')   AS heure_fin_fmt,
    s.type_seance,
    m.id_module,
    m.code_mod,
    m.intitule AS nom_module,
    e.id_ens,
    e.nom || ' ' || e.prenom AS nom_enseignant,
    sa.id_salle,
    sa.code_salle,
    sa.type_salle,
    sa.capacite,
    s.id_groupe,
    g.code_groupe,
    NVL(s.id_niveau, g.id_niveau) AS id_niveau_cible,
    n.code_niveau,
    f.code_filiere,
    c.libelle_cycle,
    fn_effectif_concerne(s.type_seance, s.id_groupe, s.id_niveau) AS effectif_concerne
FROM SEANCE s
JOIN MODULE m      ON s.id_module = m.id_module
JOIN ENSEIGNANT e  ON s.id_ens    = e.id_ens
JOIN SALLE sa      ON s.id_salle  = sa.id_salle
LEFT JOIN GROUPE g ON s.id_groupe = g.id_groupe
JOIN NIVEAU n      ON NVL(s.id_niveau, g.id_niveau) = n.id_niveau
JOIN FILIERE f     ON n.id_filiere = f.id_filiere
JOIN CYCLE c       ON f.id_cycle   = c.id_cycle;

-- 6. Vue de la charge horaire des enseignants
CREATE OR REPLACE VIEW v_charge_enseignants AS
SELECT
    e.id_ens,
    e.matricule,
    e.nom || ' ' || e.prenom AS nom_complet,
    e.type_ens,
    e.grade,
    e.specialite,
    e.charge_max_heures,
    fn_charge_horaire_ens(e.id_ens) AS charge_actuelle_heures,
    COUNT(s.id_seance)              AS nb_seances
FROM ENSEIGNANT e
LEFT JOIN SEANCE s ON s.id_ens = e.id_ens
GROUP BY e.id_ens, e.matricule, e.nom, e.prenom, e.type_ens, e.grade, e.specialite, e.charge_max_heures
ORDER BY charge_actuelle_heures DESC, e.nom;

-- 7. Vue d'occupation des salles
CREATE OR REPLACE VIEW v_occupation_salles AS
SELECT
    sa.id_salle,
    sa.code_salle,
    sa.nom_salle,
    sa.type_salle,
    sa.capacite,
    sa.batiment,
    COUNT(s.id_seance) AS nb_seances_semaine,
    ROUND(NVL(SUM(s.heure_fin - s.heure_debut), 0) / 60, 2) AS heures_occupees
FROM SALLE sa
LEFT JOIN SEANCE s ON s.id_salle = sa.id_salle
GROUP BY sa.id_salle, sa.code_salle, sa.nom_salle, sa.type_salle, sa.capacite, sa.batiment
ORDER BY heures_occupees DESC, sa.code_salle;

COMMIT;
