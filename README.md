# ISSAT Sousse — Gestion des Enseignements Universitaires (Oracle SQL/PLSQL & PHP OCI8)

Mini-projet **Ingénierie de Bases de Données (LSI-A2, AU 2026–2027)** encadré par **Dr. Omar HADDAD**.

## Fonctionnalités principales
- **Modélisation 3FN (Oracle 23ai)** : Cycles (`Licence`, `Cycle Préparatoire`, `Cycle Ingénieur`, `Master`), Filières (`LSI`, `EEA`, `GM`, `ENRG`, `MPI`, `ING_GL`, `ING_MECA`, `MAST_IS`), Niveaux, Groupes, Étudiants (~190), Enseignants (`PERMANENT` / `VACATAIRE`), Modules, Salles, Séances (`CM` / `TD` / `TP`), Audit et Utilisateurs.
- **Logique métier PL/SQL** ([`sql/03_plsql_objects.sql`](sql/03_plsql_objects.sql)) :
  - **5 Fonctions** (`fn_total_heures_module`, `fn_nb_seances_groupe`, `fn_salle_disponible`, `fn_charge_horaire_ens`, `fn_effectif_concerne`).
  - **3 Triggers** : Trigger composé `trg_seance_conflits` (`-20001`..`-20003` sans erreur `ORA-04091`), `trg_seance_capacite_type` (`-20004`..`-20006`), et `trg_seance_audit`.
  - **Package `pkg_gestion_enseignements`** avec procédures transactionnelles, **curseurs explicites** (classique & paramétré) et `SYS_REFCURSOR`.
- **Dashboard Web PHP OCI8 & RBAC** ([`web/`](web/)) : Accès différencié (`ADMIN`, `ENSEIGNANT`, `ETUDIANT`), graphiques des effectifs par cycle/section, plannings hebdomadaires et planification PL/SQL en direct.

## Lancer en local avec Docker (Oracle 23ai Free + PHP 8.2 OCI8)
```bash
docker compose up -d --build
```
Puis ouvrir **http://localhost:8080** :
- `admin` / `admin123` (**ADMIN**)
- `ens_haddad` / `prof123` (**ENSEIGNANT**)
- `etu_yassin` / `etu123` (**ETUDIANT**)

## Tester la suite PL/SQL
```bash
docker exec issat-oracle-db sqlplus -s issat/issat_password@//localhost:1521/FREEPDB1 "@/opt/tests/test_plsql.sql"
```

## Structure du dépôt
- `sql/` — Scripts de création (`01`), données (`02`), objets PL/SQL (`03`) et vues (`04`)
- `web/` — Interface web PHP OCI8 + Chart.js
- `docker/` — Dockerfile PHP 8.2 + Oracle Instant Client 21.15 + `oci8`
- `tests/` — Suite de tests automatisés PL/SQL (`test_plsql.sql`)
- `docs/` — Rapport complet du mini-projet ([`docs/rapport.md`](docs/rapport.md))
- `vercel-demo/` — Démo interactive statique hébergée sur Vercel
