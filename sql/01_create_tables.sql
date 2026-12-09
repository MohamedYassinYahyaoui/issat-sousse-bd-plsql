-- ============================================================================
-- ISSAT Sousse - Gestion des Enseignements Universitaires
-- Script 01 : Creation des tables, sequences, contraintes et index (3FN)
-- SGBD : Oracle Database
-- ============================================================================

ALTER SESSION SET CONTAINER = FREEPDB1;
ALTER SESSION SET CURRENT_SCHEMA = issat;

-- ----------------------------------------------------------------------------
-- 1. SEQUENCES
-- ----------------------------------------------------------------------------
CREATE SEQUENCE seq_cycle       START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_filiere     START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_niveau      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_semestre    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_module      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_enseignant  START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_groupe      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_etudiant    START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_salle       START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_affectation START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_seance      START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_audit       START WITH 1 INCREMENT BY 1 NOCACHE;
CREATE SEQUENCE seq_user        START WITH 1 INCREMENT BY 1 NOCACHE;

-- ----------------------------------------------------------------------------
-- 2. TABLES DE STRUCTURE ACADEMIQUE (ISSAT Sousse)
-- ----------------------------------------------------------------------------
CREATE TABLE CYCLE (
    id_cycle      NUMBER        DEFAULT seq_cycle.NEXTVAL PRIMARY KEY,
    code_cycle    VARCHAR2(10)  NOT NULL UNIQUE,
    libelle_cycle VARCHAR2(60)  NOT NULL,
    duree_annees  NUMBER(1)     NOT NULL CHECK (duree_annees BETWEEN 1 AND 5)
);

CREATE TABLE FILIERE (
    id_filiere    NUMBER        DEFAULT seq_filiere.NEXTVAL PRIMARY KEY,
    code_filiere  VARCHAR2(15)  NOT NULL UNIQUE,
    nom_filiere   VARCHAR2(120) NOT NULL,
    departement   VARCHAR2(100) NOT NULL,
    id_cycle      NUMBER        NOT NULL,
    CONSTRAINT fk_filiere_cycle FOREIGN KEY (id_cycle) REFERENCES CYCLE(id_cycle)
);

CREATE TABLE NIVEAU (
    id_niveau     NUMBER        DEFAULT seq_niveau.NEXTVAL PRIMARY KEY,
    code_niveau   VARCHAR2(20)  NOT NULL UNIQUE,
    libelle_niveau VARCHAR2(80) NOT NULL,
    ordre_niveau  NUMBER(1)     NOT NULL CHECK (ordre_niveau BETWEEN 1 AND 5),
    id_filiere    NUMBER        NOT NULL,
    CONSTRAINT fk_niveau_filiere FOREIGN KEY (id_filiere) REFERENCES FILIERE(id_filiere)
);

CREATE TABLE SEMESTRE (
    id_semestre     NUMBER       DEFAULT seq_semestre.NEXTVAL PRIMARY KEY,
    code_semestre   VARCHAR2(10) NOT NULL UNIQUE,
    libelle_semestre VARCHAR2(40) NOT NULL,
    numero_semestre NUMBER(1)    NOT NULL CHECK (numero_semestre IN (1, 2))
);

CREATE TABLE MODULE (
    id_module    NUMBER        DEFAULT seq_module.NEXTVAL PRIMARY KEY,
    code_mod     VARCHAR2(15)  NOT NULL UNIQUE,
    intitule     VARCHAR2(120) NOT NULL,
    coefficient  NUMBER(3,1)   NOT NULL CHECK (coefficient > 0),
    vol_cm       NUMBER(4,1)   DEFAULT 0 NOT NULL CHECK (vol_cm >= 0),
    vol_td       NUMBER(4,1)   DEFAULT 0 NOT NULL CHECK (vol_td >= 0),
    vol_tp       NUMBER(4,1)   DEFAULT 0 NOT NULL CHECK (vol_tp >= 0),
    id_niveau    NUMBER        NOT NULL,
    id_semestre  NUMBER        NOT NULL,
    CONSTRAINT fk_module_niveau   FOREIGN KEY (id_niveau)   REFERENCES NIVEAU(id_niveau),
    CONSTRAINT fk_module_semestre FOREIGN KEY (id_semestre) REFERENCES SEMESTRE(id_semestre),
    CONSTRAINT chk_module_vol_pos CHECK (vol_cm + vol_td + vol_tp > 0)
);

-- ----------------------------------------------------------------------------
-- 3. ENSEIGNANTS, GROUPES, ETUDIANTS & SALLES
-- ----------------------------------------------------------------------------
CREATE TABLE ENSEIGNANT (
    id_ens            NUMBER        DEFAULT seq_enseignant.NEXTVAL PRIMARY KEY,
    matricule         VARCHAR2(20)  NOT NULL UNIQUE,
    nom               VARCHAR2(60)  NOT NULL,
    prenom            VARCHAR2(60)  NOT NULL,
    email             VARCHAR2(120) NOT NULL UNIQUE,
    type_ens          VARCHAR2(15)  NOT NULL CHECK (type_ens IN ('PERMANENT', 'VACATAIRE')),
    grade             VARCHAR2(50)  NOT NULL,
    specialite        VARCHAR2(100) NOT NULL,
    charge_max_heures NUMBER(4,1)   DEFAULT 18 NOT NULL CHECK (charge_max_heures > 0)
);

CREATE TABLE GROUPE (
    id_groupe      NUMBER       DEFAULT seq_groupe.NEXTVAL PRIMARY KEY,
    code_groupe    VARCHAR2(25) NOT NULL UNIQUE,
    nom_groupe     VARCHAR2(60) NOT NULL,
    effectif_prevu NUMBER(3)    NOT NULL CHECK (effectif_prevu > 0),
    id_niveau      NUMBER       NOT NULL,
    CONSTRAINT fk_groupe_niveau FOREIGN KEY (id_niveau) REFERENCES NIVEAU(id_niveau)
);

CREATE TABLE ETUDIANT (
    id_etu          NUMBER        DEFAULT seq_etudiant.NEXTVAL PRIMARY KEY,
    num_inscription VARCHAR2(20)  NOT NULL UNIQUE,
    nom             VARCHAR2(60)  NOT NULL,
    prenom          VARCHAR2(60)  NOT NULL,
    email           VARCHAR2(120) NOT NULL UNIQUE,
    date_naiss      DATE          NOT NULL,
    statut          VARCHAR2(15)  DEFAULT 'ACTIF' NOT NULL CHECK (statut IN ('ACTIF', 'SUSPENDU', 'DIPLOME')),
    id_groupe       NUMBER        NOT NULL,
    CONSTRAINT fk_etudiant_groupe FOREIGN KEY (id_groupe) REFERENCES GROUPE(id_groupe)
);

CREATE TABLE SALLE (
    id_salle    NUMBER        DEFAULT seq_salle.NEXTVAL PRIMARY KEY,
    code_salle  VARCHAR2(20)  NOT NULL UNIQUE,
    nom_salle   VARCHAR2(80)  NOT NULL,
    type_salle  VARCHAR2(20)  NOT NULL CHECK (type_salle IN ('AMPHI', 'ORDINAIRE', 'LABO_INFO', 'SALLE_SPEC')),
    capacite    NUMBER(3)     NOT NULL CHECK (capacite > 0),
    batiment    VARCHAR2(40)  NOT NULL,
    equipements VARCHAR2(200)
);

-- ----------------------------------------------------------------------------
-- 4. AFFECTATION PEDAGOGIQUE & PLANIFICATION DES SEANCES
-- ----------------------------------------------------------------------------
CREATE TABLE AFFECTATION_PEDAGOGIQUE (
    id_affectation NUMBER       DEFAULT seq_affectation.NEXTVAL PRIMARY KEY,
    id_ens         NUMBER       NOT NULL,
    id_module      NUMBER       NOT NULL,
    type_seance    VARCHAR2(5)  NOT NULL CHECK (type_seance IN ('CM', 'TD', 'TP')),
    annee_univ     VARCHAR2(12) DEFAULT '2026-2027' NOT NULL,
    CONSTRAINT fk_aff_ens    FOREIGN KEY (id_ens)    REFERENCES ENSEIGNANT(id_ens),
    CONSTRAINT fk_aff_module FOREIGN KEY (id_module) REFERENCES MODULE(id_module),
    CONSTRAINT uq_aff_ens_mod_type UNIQUE (id_ens, id_module, type_seance, annee_univ)
);

CREATE TABLE SEANCE (
    id_seance    NUMBER       DEFAULT seq_seance.NEXTVAL PRIMARY KEY,
    id_module    NUMBER       NOT NULL,
    type_seance  VARCHAR2(5)  NOT NULL CHECK (type_seance IN ('CM', 'TD', 'TP')),
    id_ens       NUMBER       NOT NULL,
    id_salle     NUMBER       NOT NULL,
    id_groupe    NUMBER,
    id_niveau    NUMBER,
    jour_semaine VARCHAR2(10) NOT NULL CHECK (jour_semaine IN ('LUNDI', 'MARDI', 'MERCREDI', 'JEUDI', 'VENDREDI', 'SAMEDI')),
    heure_debut  NUMBER(4)    NOT NULL CHECK (heure_debut BETWEEN 480 AND 1110),
    heure_fin    NUMBER(4)    NOT NULL CHECK (heure_fin BETWEEN 510 AND 1170),
    annee_univ   VARCHAR2(12) DEFAULT '2026-2027' NOT NULL,
    CONSTRAINT fk_seance_module FOREIGN KEY (id_module) REFERENCES MODULE(id_module),
    CONSTRAINT fk_seance_ens    FOREIGN KEY (id_ens)    REFERENCES ENSEIGNANT(id_ens),
    CONSTRAINT fk_seance_salle  FOREIGN KEY (id_salle)  REFERENCES SALLE(id_salle),
    CONSTRAINT fk_seance_groupe FOREIGN KEY (id_groupe) REFERENCES GROUPE(id_groupe),
    CONSTRAINT fk_seance_niveau FOREIGN KEY (id_niveau) REFERENCES NIVEAU(id_niveau),
    CONSTRAINT chk_seance_horaire CHECK (heure_fin > heure_debut),
    CONSTRAINT chk_seance_cible CHECK (
        (type_seance = 'CM' AND id_niveau IS NOT NULL AND id_groupe IS NULL)
        OR
        (type_seance IN ('TD', 'TP') AND id_groupe IS NOT NULL AND id_niveau IS NULL)
    )
);

-- ----------------------------------------------------------------------------
-- 5. AUDIT & UTILISATEURS (CONTROLE D'ACCES PAR ROLE)
-- ----------------------------------------------------------------------------
CREATE TABLE AUDIT_SEANCE (
    id_audit    NUMBER        DEFAULT seq_audit.NEXTVAL PRIMARY KEY,
    id_seance   NUMBER        NOT NULL,
    action_type VARCHAR2(15)  NOT NULL CHECK (action_type IN ('INSERT', 'UPDATE', 'DELETE')),
    details     VARCHAR2(400) NOT NULL,
    date_action TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    auteur      VARCHAR2(60)  DEFAULT USER NOT NULL
);

CREATE TABLE UTILISATEUR (
    id_user       NUMBER        DEFAULT seq_user.NEXTVAL PRIMARY KEY,
    username      VARCHAR2(50)  NOT NULL UNIQUE,
    password_hash VARCHAR2(128) NOT NULL,
    nom_complet   VARCHAR2(100) NOT NULL,
    role          VARCHAR2(15)  NOT NULL CHECK (role IN ('ADMIN', 'ENSEIGNANT', 'ETUDIANT')),
    id_ens        NUMBER,
    id_etu        NUMBER,
    actif         NUMBER(1)     DEFAULT 1 NOT NULL CHECK (actif IN (0, 1)),
    CONSTRAINT fk_user_ens FOREIGN KEY (id_ens) REFERENCES ENSEIGNANT(id_ens),
    CONSTRAINT fk_user_etu FOREIGN KEY (id_etu) REFERENCES ETUDIANT(id_etu)
);

-- ----------------------------------------------------------------------------
-- 6. INDEX DE PERFORMANCE
-- ----------------------------------------------------------------------------
CREATE INDEX idx_seance_jour_heure ON SEANCE(jour_semaine, heure_debut, heure_fin);
CREATE INDEX idx_seance_ens        ON SEANCE(id_ens);
CREATE INDEX idx_seance_salle      ON SEANCE(id_salle);
CREATE INDEX idx_seance_groupe     ON SEANCE(id_groupe);
CREATE INDEX idx_seance_niveau     ON SEANCE(id_niveau);
CREATE INDEX idx_etudiant_groupe   ON ETUDIANT(id_groupe);
CREATE INDEX idx_groupe_niveau     ON GROUPE(id_niveau);

COMMIT;
