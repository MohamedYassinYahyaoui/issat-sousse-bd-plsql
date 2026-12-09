# Rapport de Mini-Projet — Ingénierie de Bases de Données

**Établissement :** Institut Supérieur des Sciences Appliquées et de Technologie de Sousse (ISSAT Sousse)  
**Filière :** LSI-A2 — Année Universitaire 2026–2027  
**Encadrant :** Dr. Omar HADDAD  
**Sujet :** Gestion des enseignements universitaires, planification sans conflits et suivi des effectifs  

---

## 1. Contexte et Analyse du Besoin

### 1.1 Problématique
La gestion pédagogique au sein d'un établissement universitaire (tel que l'ISSAT Sousse) repose sur un ensemble d'informations interdépendantes : cycles, filières (sections), niveaux, semestres, modules, enseignants, groupes, étudiants, salles et séances planifiées. Lorsque ces données sont dispersées dans des fichiers Excel ou des plannings statiques, on observe des erreurs fréquentes :
- chevauchements d'horaires pour un enseignant ou un groupe ;
- double réservation d'une salle ;
- affectation de séances dans des salles de capacité insuffisante ou de type inadapté (ex. TP dans un amphithéâtre) ;
- absence de traçabilité des modifications et difficulté à consolider les effectifs par cycle ou par section.

### 1.2 Acteurs et Contrôle d'Accès (RBAC)
1. **Direction / Scolarité (`ADMIN`)** : Accès complet aux statistiques de l'institut, planification/modification/suppression des séances via PL/SQL, recherche de salles libres, suivi de la charge horaire des enseignants et consultation du journal d'audit.
2. **Enseignant (`ENSEIGNANT`)** : Consultation de son planning hebdomadaire, de sa charge horaire calculée par PL/SQL et des statistiques générales de l'institut.
3. **Étudiant (`ETUDIANT`)** : Consultation de l'emploi du temps de son groupe (TD/TP + CM de promotion), de ses modules et coefficients, et des effectifs de l'institut.

### 1.3 Règles de Gestion et Contraintes Métier
- Un enseignant ne peut pas assurer deux séances simultanées (`ORA-20001`).
- Une salle ne peut pas accueillir deux séances sur un même créneau (`ORA-20002`).
- Un groupe (ou une promotion entière lors d'un CM) ne peut pas avoir deux séances qui se chevauchent (`ORA-20003`).
- La capacité de la salle doit être supérieure ou égale à l'effectif concerné (`ORA-20004`).
- Une séance de `TP` doit obligatoirement se dérouler dans un `LABO_INFO` ou `SALLE_SPEC` (`ORA-20005`), et un `CM` dans un `AMPHI` ou une salle `ORDINAIRE` (`ORA-20006`).

---

## 2. Modèle Conceptuel de Données (MCD)

```mermaid
erDiagram
    CYCLE ||--o{ FILIERE : "regroupe"
    FILIERE ||--o{ NIVEAU : "structure"
    NIVEAU ||--o{ GROUPE : "contient"
    NIVEAU ||--o{ MODULE : "programme"
    SEMESTRE ||--o{ MODULE : "planifie"
    GROUPE ||--o{ ETUDIANT : "inscrit"
    ENSEIGNANT ||--o{ AFFECTATION_PEDAGOGIQUE : "assure"
    MODULE ||--o{ AFFECTATION_PEDAGOGIQUE : "concerne"
    MODULE ||--o{ SEANCE : "realise"
    ENSEIGNANT ||--o{ SEANCE : "anime"
    SALLE ||--o{ SEANCE : "accueille"
    GROUPE o|--o{ SEANCE : "suit (TD/TP)"
    NIVEAU o|--o{ SEANCE : "suit (CM)"
    ENSEIGNANT o|--o| UTILISATEUR : "possede"
    ETUDIANT o|--o| UTILISATEUR : "possede"
```

---

## 3. Modèle Relationnel (Normalisé en 3FN)

- **`CYCLE`**(<u>`id_cycle`</u>, `code_cycle` UNIQUE, `libelle_cycle`, `duree_annees`)
- **`FILIERE`**(<u>`id_filiere`</u>, `code_filiere` UNIQUE, `nom_filiere`, `departement`, `#id_cycle`)
- **`NIVEAU`**(<u>`id_niveau`</u>, `code_niveau` UNIQUE, `libelle_niveau`, `ordre_niveau`, `#id_filiere`)
- **`SEMESTRE`**(<u>`id_semestre`</u>, `code_semestre` UNIQUE, `libelle_semestre`, `numero_semestre`)
- **`MODULE`**(<u>`id_module`</u>, `code_mod` UNIQUE, `intitule`, `coefficient`, `vol_cm`, `vol_td`, `vol_tp`, `#id_niveau`, `#id_semestre`)
- **`ENSEIGNANT`**(<u>`id_ens`</u>, `matricule` UNIQUE, `nom`, `prenom`, `email` UNIQUE, `type_ens`, `grade`, `specialite`, `charge_max_heures`)
- **`GROUPE`**(<u>`id_groupe`</u>, `code_groupe` UNIQUE, `nom_groupe`, `effectif_prevu`, `#id_niveau`)
- **`ETUDIANT`**(<u>`id_etu`</u>, `num_inscription` UNIQUE, `nom`, `prenom`, `email` UNIQUE, `date_naiss`, `statut`, `#id_groupe`)
- **`SALLE`**(<u>`id_salle`</u>, `code_salle` UNIQUE, `nom_salle`, `type_salle`, `capacite`, `batiment`, `equipements`)
- **`AFFECTATION_PEDAGOGIQUE`**(<u>`id_affectation`</u>, `#id_ens`, `#id_module`, `type_seance`, `annee_univ`)
- **`SEANCE`**(<u>`id_seance`</u>, `#id_module`, `type_seance`, `#id_ens`, `#id_salle`, `#id_groupe`, `#id_niveau`, `jour_semaine`, `heure_debut`, `heure_fin`, `annee_univ`)
- **`AUDIT_SEANCE`**(<u>`id_audit`</u>, `id_seance`, `action_type`, `details`, `date_action`, `auteur`)
- **`UTILISATEUR`**(<u>`id_user`</u>, `username` UNIQUE, `password_hash`, `nom_complet`, `role`, `#id_ens`, `#id_etu`, `actif`)

---

## 4. Logique Métier PL/SQL (`sql/03_plsql_objects.sql`)

| Type | Nom | Rôle |
| :--- | :--- | :--- |
| **Fonction** | `fn_total_heures_module` | Retourne `vol_cm + vol_td + vol_tp` d'un module |
| **Fonction** | `fn_nb_seances_groupe` | Compte les séances hebdomadaires d'un groupe (TD/TP + CM) |
| **Fonction** | `fn_salle_disponible` | Retourne `1` si la salle est libre sur le créneau, `0` sinon |
| **Fonction** | `fn_charge_horaire_ens` | Calcule le volume horaire hebdomadaire d'un enseignant |
| **Fonction** | `fn_effectif_concerne` | Calcule l'effectif d'un groupe (TD/TP) ou d'une promotion (CM) |
| **Trigger Composé** | `trg_seance_conflits` | Empêche tout conflit enseignant (`-20001`), salle (`-20002`) et groupe/promo (`-20003`) sans erreur `ORA-04091` |
| **Trigger Ligne** | `trg_seance_capacite_type` | Vérifie la capacité (`-20004`) et la cohérence type de salle / type de séance (`-20005`, `-20006`) |
| **Trigger Audit** | `trg_seance_audit` | Journalise chaque `INSERT`, `UPDATE`, `DELETE` dans `AUDIT_SEANCE` |
| **Package** | `pkg_gestion_enseignements` | Regroupe `pr_ajouter_seance`, `pr_modifier_affectation`, `pr_supprimer_seance`, `pr_afficher_charge_ens` (curseur explicite), `pr_rapport_effectifs_institut` (curseur explicite paramétré) et `pr_get_salles_libres` (`SYS_REFCURSOR`) |

---

## 5. Architecture Technique (Docker + Oracle 23ai + PHP OCI8)

- **`oracle-db`** : Conteneur `gvenzl/oracle-free:23-slim` initialisant automatiquement `01_create_tables.sql`, `02_seed_data.sql`, `03_plsql_objects.sql` et `04_views_queries.sql` au démarrage.
- **`php-web`** : Conteneur `php:8.2-apache` avec Oracle Instant Client 21.15 et l'extension `oci8` exposant l'interface web sur `http://localhost:8080`.

---

## 6. Scénarios de Tests et Validation (`tests/test_plsql.sql`)

1. Vérification des 5 fonctions PL/SQL et des 2 procédures à curseurs explicites.
2. Insertion d'une séance valide via `pkg_gestion_enseignements.pr_ajouter_seance`.
3. Rejet automatique des cas d'erreur :
   - Conflit enseignant (`ORA-20001`)
   - Double réservation de salle (`ORA-20002`)
   - Chevauchement de groupe (`ORA-20003`)
   - Capacité insuffisante (`ORA-20004`)
   - Type de salle inadapté (`ORA-20005`)
4. Vérification de la journalisation dans `AUDIT_SEANCE`.
