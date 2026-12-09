-- ============================================================================
-- ISSAT Sousse - Gestion des Enseignements Universitaires
-- Script 02 : Jeu de donnees realiste (ISSAT Sousse : Licence, Prepa, Ing, Master)
-- ============================================================================

SET DEFINE OFF;
ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = issat;

-- ----------------------------------------------------------------------------
-- 1. CYCLES (4 cycles comme a l'ISSAT Sousse / INSAT)
-- ----------------------------------------------------------------------------
INSERT INTO CYCLE (id_cycle, code_cycle, libelle_cycle, duree_annees) VALUES (1, 'LIC',  'Licence',              3);
INSERT INTO CYCLE (id_cycle, code_cycle, libelle_cycle, duree_annees) VALUES (2, 'PREP', 'Cycle Preparatoire',   2);
INSERT INTO CYCLE (id_cycle, code_cycle, libelle_cycle, duree_annees) VALUES (3, 'ING',  'Cycle Ingenieur',      3);
INSERT INTO CYCLE (id_cycle, code_cycle, libelle_cycle, duree_annees) VALUES (4, 'MAST', 'Master',               2);

-- ----------------------------------------------------------------------------
-- 2. FILIERES / SECTIONS
-- ----------------------------------------------------------------------------
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (1, 'LSI',      'Licence en Sciences de l''Informatique',              'Informatique',      1);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (2, 'EEA',      'Licence en Electronique, Electrotechnique et Auto.',   'Genie Electrique',  1);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (3, 'GM',       'Licence en Genie Mecanique',                          'Genie Mecanique',   1);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (4, 'ENRG',     'Licence en Energetique',                              'Energetique',       1);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (5, 'MPI',      'Cycle Preparatoire Maths-Physique-Informatique',      'Sciences de Base',  2);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (6, 'ING_GL',   'Cycle Ingenieur en Genie Logiciel',                   'Informatique',      3);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (7, 'ING_MECA', 'Cycle Ingenieur en Mecatronique',                     'Genie Mecanique',   3);
INSERT INTO FILIERE (id_filiere, code_filiere, nom_filiere, departement, id_cycle) VALUES (8, 'MAST_IS',  'Master Ingenierie des Systemes et Data',              'Informatique',      4);

-- ----------------------------------------------------------------------------
-- 3. NIVEAUX
-- ----------------------------------------------------------------------------
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (1,  'LSI-A1',     '1ere Annee LSI',           1, 1);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (2,  'LSI-A2',     '2eme Annee LSI',           2, 1);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (3,  'LSI-A3',     '3eme Annee LSI',           3, 1);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (4,  'EEA-A1',     '1ere Annee EEA',           1, 2);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (5,  'EEA-A2',     '2eme Annee EEA',           2, 2);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (6,  'GM-A1',      '1ere Annee GM',            1, 3);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (7,  'ENRG-A1',    '1ere Annee Energetique',   1, 4);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (8,  'MPI-1',      '1ere Annee Prepa MPI',     1, 5);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (9,  'MPI-2',      '2eme Annee Prepa MPI',     2, 5);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (10, 'ING-GL-1',   '1ere Annee Ing. GL',       1, 6);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (11, 'ING-GL-2',   '2eme Annee Ing. GL',       2, 6);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (12, 'ING-MECA-1', '1ere Annee Ing. Meca',     1, 7);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (13, 'M1-IS',      'Master 1 Info & Data',     1, 8);
INSERT INTO NIVEAU (id_niveau, code_niveau, libelle_niveau, ordre_niveau, id_filiere) VALUES (14, 'M2-IS',      'Master 2 Info & Data',     2, 8);

-- ----------------------------------------------------------------------------
-- 4. SEMESTRES
-- ----------------------------------------------------------------------------
INSERT INTO SEMESTRE (id_semestre, code_semestre, libelle_semestre, numero_semestre) VALUES (1, 'S1', 'Semestre 1 (Automne)',   1);
INSERT INTO SEMESTRE (id_semestre, code_semestre, libelle_semestre, numero_semestre) VALUES (2, 'S2', 'Semestre 2 (Printemps)', 2);

-- ----------------------------------------------------------------------------
-- 5. MODULES
-- ----------------------------------------------------------------------------
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (1,  '1306-BD',   'Ingenierie de Bases de Donnees',        3.0, 21, 10.5, 10.5, 2,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (2,  '1301-ALG',  'Algorithmique et Structures de Donnees', 3.0, 21, 14,   14,   1,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (3,  '1302-SYS',  'Systemes d''Exploitation',              2.5, 21, 10.5, 10.5, 2,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (4,  '1303-RES',  'Reseaux Informatiques',                 2.5, 21, 10.5, 10.5, 2,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (5,  '1304-WEB',  'Developpement Web Avance',              2.0, 14, 7,    14,   2,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (6,  '1401-IA',   'Intelligence Artificielle',             3.0, 21, 10.5, 10.5, 3,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (7,  '2101-AUT',  'Automatique Lineaire',                  2.5, 21, 10.5, 10.5, 4,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (8,  '3101-RDM',  'Resistance des Materiaux',              2.5, 21, 14,   7,    6,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (9,  '4101-ANA',  'Analyse Mathematique 1',                3.5, 28, 21,   0,    8,  1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (10, '5101-ARCH', 'Architecture Logicielle',               3.0, 21, 10.5, 10.5, 10, 1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (11, '6101-BIGD', 'Big Data et Cloud Computing',           3.0, 21, 7,    14,   13, 1);
INSERT INTO MODULE (id_module, code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, id_niveau, id_semestre) VALUES (12, '6201-ML',   'Machine Learning Avance',               3.0, 21, 7,    14,   14, 1);

-- ----------------------------------------------------------------------------
-- 6. ENSEIGNANTS (14 enseignants : permanents et vacataires)
-- ----------------------------------------------------------------------------
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (1,  'ENS-001', 'HADDAD',     'Omar',      'omar.haddad@issatso.u-sousse.tn',     'PERMANENT', 'Maitre Assistant', 'Bases de Donnees',        14);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (2,  'ENS-002', 'BEN SALEM',  'Amira',     'amira.bensalem@issatso.u-sousse.tn',  'PERMANENT', 'Professeur',       'Algorithmique & IA',      12);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (3,  'ENS-003', 'TRABELSI',   'Mehdi',     'mehdi.trabelsi@issatso.u-sousse.tn',  'PERMANENT', 'Maitre Assistant', 'Systemes & Reseaux',      14);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (4,  'ENS-004', 'GHARBI',     'Salma',     'salma.gharbi@issatso.u-sousse.tn',    'PERMANENT', 'Maitre de Conf.',  'Genie Logiciel',          12);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (5,  'ENS-005', 'KHELIFI',    'Walid',     'walid.khelifi@issatso.u-sousse.tn',   'VACATAIRE', 'Expert Industrie', 'Developpement Web',       10);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (6,  'ENS-006', 'MANSOURI',   'Ines',      'ines.mansouri@issatso.u-sousse.tn',   'PERMANENT', 'Maitre Assistant', 'Automatique',             14);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (7,  'ENS-007', 'BOUAZIZ',    'Karim',     'karim.bouaziz@issatso.u-sousse.tn',   'PERMANENT', 'Maitre de Conf.',  'Genie Mecanique',         12);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (8,  'ENS-008', 'JAZIRI',     'Nour',      'nour.jaziri@issatso.u-sousse.tn',     'PERMANENT', 'Maitre Assistant', 'Mathematiques Appliquees',14);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (9,  'ENS-009', 'SAIDI',      'Hichem',    'hichem.saidi@issatso.u-sousse.tn',    'VACATAIRE', 'Consultant Cloud', 'Big Data & Cloud',        8);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (10, 'ENS-010', 'AYARI',      'Mouna',     'mouna.ayari@issatso.u-sousse.tn',     'PERMANENT', 'Assistant',        'Energetique',             16);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (11, 'ENS-011', 'CHAABANE',   'Rami',      'rami.chaabane@issatso.u-sousse.tn',   'VACATAIRE', 'Ingenieur Senior', 'Securite & Reseaux',      8);
INSERT INTO ENSEIGNANT (id_ens, matricule, nom, prenom, email, type_ens, grade, specialite, charge_max_heures) VALUES (12, 'ENS-012', 'BELHAJ',     'Sonia',     'sonia.belhaj@issatso.u-sousse.tn',    'PERMANENT', 'Professeur',       'Data Science & ML',       12);

-- ----------------------------------------------------------------------------
-- 7. GROUPES PEDAGOGIQUES
-- ----------------------------------------------------------------------------
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (1,  'LSI-A1-G1',  'LSI 1ere Annee - G1',     22, 1);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (2,  'LSI-A1-G2',  'LSI 1ere Annee - G2',     22, 1);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (3,  'LSI-A2-G1',  'LSI 2eme Annee - G1',     20, 2);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (4,  'LSI-A2-G2',  'LSI 2eme Annee - G2',     20, 2);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (5,  'LSI-A3-G1',  'LSI 3eme Annee - G1',     18, 3);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (6,  'EEA-A1-G1',  'EEA 1ere Annee - G1',     20, 4);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (7,  'EEA-A2-G1',  'EEA 2eme Annee - G1',     18, 5);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (8,  'GM-A1-G1',   'GM 1ere Annee - G1',      20, 6);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (9,  'ENRG-A1-G1', 'Energetique 1ere - G1',   18, 7);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (10, 'MPI-1-G1',   'Prepa MPI 1 - G1',        25, 8);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (11, 'MPI-1-G2',   'Prepa MPI 1 - G2',        25, 8);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (12, 'MPI-2-G1',   'Prepa MPI 2 - G1',        24, 9);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (13, 'ING-GL-1-G1','Ing. GL 1ere - G1',       22, 10);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (14, 'ING-GL-2-G1','Ing. GL 2eme - G1',       20, 11);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (15, 'ING-MECA-G1','Ing. Mecatronique 1 - G1',18, 12);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (16, 'M1-IS-G1',   'Master 1 IS - G1',        18, 13);
INSERT INTO GROUPE (id_groupe, code_groupe, nom_groupe, effectif_prevu, id_niveau) VALUES (17, 'M2-IS-G1',   'Master 2 IS - G1',        15, 14);

-- ----------------------------------------------------------------------------
-- 8. SALLES
-- ----------------------------------------------------------------------------
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (1,  'AMPHI-A',     'Amphitheatre Ibn Khaldoun', 'AMPHI',      150, 'Bloc Central',  'Videoprojecteur, Sonorisation');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (2,  'AMPHI-B',     'Amphitheatre Al Khawarizmi','AMPHI',      120, 'Bloc Central',  'Videoprojecteur, Tableau blanc');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (3,  'S-101',       'Salle 101',                 'ORDINAIRE',  35,  'Bloc A',        'Videoprojecteur');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (4,  'S-102',       'Salle 102',                 'ORDINAIRE',  35,  'Bloc A',        'Videoprojecteur');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (5,  'S-103',       'Salle 103',                 'ORDINAIRE',  30,  'Bloc A',        'Tableau interactif');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (6,  'S-201',       'Salle 201',                 'ORDINAIRE',  45,  'Bloc B',        'Videoprojecteur');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (7,  'LABO-INFO-1', 'Labo Informatique 1',       'LABO_INFO',  25,  'Bloc Info',     '25 PC Oracle/Linux');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (8,  'LABO-INFO-2', 'Labo Informatique 2',       'LABO_INFO',  25,  'Bloc Info',     '25 PC Dev & BD');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (9,  'LABO-INFO-3', 'Labo Informatique 3',       'LABO_INFO',  22,  'Bloc Info',     '22 PC IA & Data');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (10, 'LABO-RESEAU', 'Labo Reseaux & Cisco',      'SALLE_SPEC', 24,  'Bloc Info',     'Routeurs Cisco, Switchs');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (11, 'LABO-ELEC-1', 'Labo Automatique & Elec',   'SALLE_SPEC', 22,  'Bloc Tech',     'Oscilloscopes, Automates');
INSERT INTO SALLE (id_salle, code_salle, nom_salle, type_salle, capacite, batiment, equipements) VALUES (12, 'LABO-MECA-1', 'Atelier Mecanique',         'SALLE_SPEC', 22,  'Bloc Tech',     'Bancs d''essai, CAO');

-- ----------------------------------------------------------------------------
-- 9. ETUDIANTS (180+ etudiants repartis dans tous les cycles et filieres)
-- ----------------------------------------------------------------------------
INSERT INTO ETUDIANT (id_etu, num_inscription, nom, prenom, email, date_naiss, statut, id_groupe)
VALUES (1, '2026-LSI2-001', 'BEN YASSINE', 'Yassin', 'yassin.lsi2@issatso.u-sousse.tn', DATE '2005-05-14', 'ACTIF', 3);

DECLARE
    TYPE t_noms IS TABLE OF VARCHAR2(40);
    v_noms    t_noms := t_noms('BEN ALI', 'TRABELSI', 'GHARBI', 'MEJRI', 'SASSI', 'HAMDI', 'ZOUARI', 'AYARI', 'BOUAZIZ', 'JAZIRI', 'KHELIFI', 'MANSOURI', 'SLIMANI', 'REZGUI', 'CHEBBI');
    v_prenoms t_noms := t_noms('Amine', 'Sarra', 'Youssef', 'Nour', 'Firas', 'Meriem', 'Oussama', 'Rania', 'Mehdi', 'Ines', 'Skander', 'Lina', 'Aziz', 'Ons', 'Malek');
    v_id      NUMBER := 2;
    v_count   NUMBER;
    v_nom     VARCHAR2(40);
    v_prenom  VARCHAR2(40);
BEGIN
    FOR g IN (SELECT id_groupe, code_groupe FROM GROUPE ORDER BY id_groupe) LOOP
        -- Nombre d'etudiants realiste par groupe (entre 8 et 14 -> ~190 etudiants au total)
        v_count := CASE
            WHEN g.id_groupe IN (1, 2, 10, 11) THEN 14
            WHEN g.id_groupe IN (3, 4, 13)     THEN 12
            WHEN g.id_groupe IN (5, 6, 8, 12, 14) THEN 10
            ELSE 8
        END;
        FOR i IN 1..v_count LOOP
            IF NOT (g.id_groupe = 3 AND i = 1) THEN
                v_nom    := v_noms(MOD(v_id + i, v_noms.COUNT) + 1);
                v_prenom := v_prenoms(MOD(v_id * 3 + i, v_prenoms.COUNT) + 1);
                INSERT INTO ETUDIANT (id_etu, num_inscription, nom, prenom, email, date_naiss, statut, id_groupe)
                VALUES (
                    v_id,
                    '2026-' || REPLACE(g.code_groupe, '-', '') || '-' || LPAD(i, 3, '0'),
                    v_nom,
                    v_prenom,
                    'etu.' || LOWER(REPLACE(g.code_groupe, '-', '')) || '.' || i || '@issatso.u-sousse.tn',
                    DATE '2004-01-15' + MOD(v_id * 17, 900),
                    'ACTIF',
                    g.id_groupe
                );
                v_id := v_id + 1;
            END IF;
        END LOOP;
    END LOOP;
END;
/

-- ----------------------------------------------------------------------------
-- 10. AFFECTATIONS PEDAGOGIQUES
-- ----------------------------------------------------------------------------
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (1,  1,  1,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (2,  1,  1,  'TD');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (3,  1,  1,  'TP');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (4,  2,  2,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (5,  2,  6,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (6,  3,  3,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (7,  3,  4,  'TP');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (8,  5,  5,  'TP');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (9,  6,  7,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (10, 7,  8,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (11, 8,  9,  'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (12, 4,  10, 'CM');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (13, 9,  11, 'TP');
INSERT INTO AFFECTATION_PEDAGOGIQUE (id_affectation, id_ens, id_module, type_seance) VALUES (14, 12, 12, 'CM');

-- ----------------------------------------------------------------------------
-- 11. SEANCES PLANIFIEES (SANS CONFLITS)
-- Creneaux en minutes : 510=08:30, 600=10:00, 615=10:15, 705=11:45, 780=13:00, 870=14:30, 885=14:45, 975=16:15
-- ----------------------------------------------------------------------------
-- LSI-A2
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (1, 1, 'CM', 1, 1, NULL, 2, 'LUNDI',    510, 600);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (2, 1, 'TD', 1, 3, 3,    NULL, 'LUNDI', 615, 705);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (3, 1, 'TP', 1, 7, 3,    NULL, 'MARDI', 510, 600);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (4, 1, 'TP', 1, 7, 4,    NULL, 'MARDI', 615, 705);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (5, 3, 'CM', 3, 2, NULL, 2, 'MERCREDI', 510, 600);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (6, 4, 'TP', 3, 10, 3,   NULL, 'JEUDI', 510, 600);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (7, 5, 'TP', 5, 8, 3,    NULL, 'VENDREDI', 510, 600);
-- LSI-A1, MPI-1, ING-GL-1, M1-IS, EEA-A1
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (8,  2,  'CM', 2,  1, NULL, 1,  'MARDI',    780, 870);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (9,  6,  'CM', 2,  3, NULL, 3,  'JEUDI',    615, 705);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (10, 7,  'TP', 6,  11, 6,   NULL, 'MERCREDI', 615, 705);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (11, 9,  'CM', 8,  2, NULL, 8,  'LUNDI',    780, 870);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (12, 10, 'CM', 4,  4, NULL, 10, 'VENDREDI', 615, 705);
INSERT INTO SEANCE (id_seance, id_module, type_seance, id_ens, id_salle, id_groupe, id_niveau, jour_semaine, heure_debut, heure_fin) VALUES (13, 11, 'TP', 9,  9, 16,   NULL, 'SAMEDI',   510, 600);

-- ----------------------------------------------------------------------------
-- 12. UTILISATEURS (3 ROLES : ADMIN, ENSEIGNANT, ETUDIANT)
-- SHA-256 hashes:
--   admin123 -> 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9
--   prof123  -> 0e8c8133015f77e2a024a3e48c59d4094a2b615d2365c879184601b95758a05d
--   etu123   -> 9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08 (test) -> computed via STANDARD_HASH
-- ----------------------------------------------------------------------------
INSERT INTO UTILISATEUR (id_user, username, password_hash, nom_complet, role, id_ens, id_etu, actif)
VALUES (1, 'admin', RAWTOHEX(STANDARD_HASH('admin123', 'SHA256')), 'Direction Scolarite ISSAT', 'ADMIN', NULL, NULL, 1);

INSERT INTO UTILISATEUR (id_user, username, password_hash, nom_complet, role, id_ens, id_etu, actif)
VALUES (2, 'ens_haddad', RAWTOHEX(STANDARD_HASH('prof123', 'SHA256')), 'Dr. Omar HADDAD', 'ENSEIGNANT', 1, NULL, 1);

INSERT INTO UTILISATEUR (id_user, username, password_hash, nom_complet, role, id_ens, id_etu, actif)
VALUES (3, 'etu_yassin', RAWTOHEX(STANDARD_HASH('etu123', 'SHA256')), 'Yassin BEN YASSINE (LSI-A2-G1)', 'ETUDIANT', NULL, 1, 1);

-- Synchroniser les sequences au-dela des IDs inseres manuellement
DECLARE
    v_dummy NUMBER;
BEGIN
    FOR i IN 1..20 LOOP v_dummy := seq_cycle.NEXTVAL; END LOOP;
    FOR i IN 1..20 LOOP v_dummy := seq_filiere.NEXTVAL; END LOOP;
    FOR i IN 1..20 LOOP v_dummy := seq_niveau.NEXTVAL; END LOOP;
    FOR i IN 1..10 LOOP v_dummy := seq_semestre.NEXTVAL; END LOOP;
    FOR i IN 1..20 LOOP v_dummy := seq_module.NEXTVAL; END LOOP;
    FOR i IN 1..20 LOOP v_dummy := seq_enseignant.NEXTVAL; END LOOP;
    FOR i IN 1..25 LOOP v_dummy := seq_groupe.NEXTVAL; END LOOP;
    FOR i IN 1..250 LOOP v_dummy := seq_etudiant.NEXTVAL; END LOOP;
    FOR i IN 1..20 LOOP v_dummy := seq_salle.NEXTVAL; END LOOP;
    FOR i IN 1..20 LOOP v_dummy := seq_affectation.NEXTVAL; END LOOP;
    FOR i IN 1..30 LOOP v_dummy := seq_seance.NEXTVAL; END LOOP;
    FOR i IN 1..10 LOOP v_dummy := seq_user.NEXTVAL; END LOOP;
END;
/

COMMIT;
