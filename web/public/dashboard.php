<?php
require_once __DIR__ . '/../config/db.php';
$user = require_auth();

$stats      = db_fetch_one("SELECT * FROM v_stats_institut");
$cycles     = db_fetch_all("SELECT * FROM v_stats_par_cycle");
$filieres   = db_fetch_all("SELECT * FROM v_stats_par_filiere");
$niveaux    = db_fetch_all("SELECT * FROM v_stats_par_niveau");

$roleData = [];
if ($user['role'] === 'ADMIN') {
    $roleData['charges'] = db_fetch_all("SELECT * FROM v_charge_enseignants");
    $roleData['salles']  = db_fetch_all("SELECT * FROM v_occupation_salles");
    $roleData['audits']  = db_fetch_all("SELECT id_audit, id_seance, action_type, details, TO_CHAR(date_action, 'DD/MM HH24:MI:SS') AS date_fmt FROM AUDIT_SEANCE ORDER BY id_audit DESC FETCH FIRST 6 ROWS ONLY");
} elseif ($user['role'] === 'ENSEIGNANT' && $user['id_ens']) {
    $roleData['ma_charge'] = db_fetch_one("SELECT * FROM v_charge_enseignants WHERE id_ens = :id", [':id' => $user['id_ens']]);
    $roleData['mes_seances'] = db_fetch_all("SELECT * FROM v_planning_complet WHERE id_ens = :id ORDER BY ordre_jour, heure_debut", [':id' => $user['id_ens']]);
} elseif ($user['role'] === 'ETUDIANT' && $user['id_groupe']) {
    $roleData['mon_groupe'] = db_fetch_one(
        "SELECT g.code_groupe, g.nom_groupe, n.id_niveau, n.code_niveau, f.nom_filiere,
                (SELECT COUNT(*) FROM ETUDIANT e WHERE e.id_groupe = g.id_groupe AND e.statut = 'ACTIF') AS nb_inscrits
           FROM GROUPE g
           JOIN NIVEAU n  ON g.id_niveau = n.id_niveau
           JOIN FILIERE f ON n.id_filiere = f.id_filiere
          WHERE g.id_groupe = :idg",
        [':idg' => $user['id_groupe']]
    );
    if ($roleData['mon_groupe']) {
        $roleData['mes_modules'] = db_fetch_all(
            "SELECT code_mod, intitule, coefficient, vol_cm, vol_td, vol_tp, fn_total_heures_module(id_module) AS total_h
               FROM MODULE WHERE id_niveau = :idn ORDER BY code_mod",
            [':idn' => $roleData['mon_groupe']['id_niveau']]
        );
    }
}

include __DIR__ . '/../includes/header.php';
?>

<section class="page-header">
    <div>
        <h1>Tableau de bord — ISSAT Sousse</h1>
        <p>Effectifs de l'institut par cycle, section (fili&egrave;re) et niveau &bull; Vue <strong><?= htmlspecialchars($user['role']) ?></strong></p>
    </div>
    <?php if ($user['role'] === 'ADMIN'): ?>
        <a href="/seances.php" class="btn btn-primary">+ Planifier une s&eacute;ance (PL/SQL)</a>
    <?php endif; ?>
</section>

<!-- KPIs Effectifs Institut -->
<section class="kpi-grid">
    <div class="kpi-card kpi-accent">
        <span class="kpi-label">Total Personnes (ISSAT)</span>
        <strong class="kpi-value"><?= (int) $stats['total_personnes'] ?></strong>
        <small>&Eacute;tudiants + Enseignants actifs</small>
    </div>
    <div class="kpi-card">
        <span class="kpi-label">&Eacute;tudiants Inscrits</span>
        <strong class="kpi-value"><?= (int) $stats['total_etudiants'] ?></strong>
        <small>R&eacute;partis sur <?= (int) $stats['total_groupes'] ?> groupes</small>
    </div>
    <div class="kpi-card">
        <span class="kpi-label">Enseignants</span>
        <strong class="kpi-value"><?= (int) $stats['total_enseignants'] ?></strong>
        <small><?= (int) $stats['ens_permanents'] ?> permanents &bull; <?= (int) $stats['ens_vacataires'] ?> vacataires</small>
    </div>
    <div class="kpi-card">
        <span class="kpi-label">Fili&egrave;res &amp; Salles</span>
        <strong class="kpi-value"><?= (int) $stats['total_filieres'] ?> / <?= (int) $stats['total_salles'] ?></strong>
        <small><?= (int) $stats['total_seances'] ?> s&eacute;ances planifi&eacute;es</small>
    </div>
</section>

<!-- Graphiques Effectifs par Cycle et par Filiere -->
<section class="grid-2">
    <div class="card">
        <h2>Effectifs par Cycle (Licence, Pr&eacute;pa, Ing&eacute;nieur, Master)</h2>
        <div class="chart-box">
            <canvas id="cycleChart"></canvas>
        </div>
        <table class="data-table compact">
            <thead>
                <tr><th>Cycle</th><th>Fili&egrave;res</th><th>Groupes</th><th>&Eacute;tudiants</th></tr>
            </thead>
            <tbody>
                <?php foreach ($cycles as $c): ?>
                <tr>
                    <td><strong><?= htmlspecialchars($c['libelle_cycle']) ?></strong></td>
                    <td><?= (int) $c['nb_filieres'] ?></td>
                    <td><?= (int) $c['nb_groupes'] ?></td>
                    <td><span class="badge"><?= (int) $c['nb_etudiants'] ?></span></td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

    <div class="card">
        <h2>Effectifs par Section / Fili&egrave;re</h2>
        <div class="chart-box">
            <canvas id="filiereChart"></canvas>
        </div>
        <table class="data-table compact">
            <thead>
                <tr><th>Section</th><th>Cycle</th><th>D&eacute;partement</th><th>&Eacute;tudiants</th></tr>
            </thead>
            <tbody>
                <?php foreach ($filieres as $f): ?>
                <tr>
                    <td><strong><?= htmlspecialchars($f['code_filiere']) ?></strong></td>
                    <td><?= htmlspecialchars($f['libelle_cycle']) ?></td>
                    <td><?= htmlspecialchars($f['departement']) ?></td>
                    <td><span class="badge"><?= (int) $f['nb_etudiants'] ?></span></td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</section>

<!-- Detail par Niveau -->
<section class="card">
    <h2>R&eacute;partition d&eacute;taill&eacute;e par Niveau</h2>
    <div class="table-responsive">
        <table class="data-table">
            <thead>
                <tr><th>Niveau</th><th>Intitul&eacute;</th><th>Fili&egrave;re</th><th>Cycle</th><th>Groupes</th><th>&Eacute;tudiants</th></tr>
            </thead>
            <tbody>
                <?php foreach ($niveaux as $n): ?>
                <tr>
                    <td><code><?= htmlspecialchars($n['code_niveau']) ?></code></td>
                    <td><?= htmlspecialchars($n['libelle_niveau']) ?></td>
                    <td><?= htmlspecialchars($n['code_filiere']) ?></td>
                    <td><?= htmlspecialchars($n['libelle_cycle']) ?></td>
                    <td><?= (int) $n['nb_groupes'] ?></td>
                    <td><strong><?= (int) $n['nb_etudiants'] ?></strong></td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</section>

<!-- Panneau Specifique au Role -->
<?php if ($user['role'] === 'ADMIN'): ?>
<section class="grid-2">
    <div class="card">
        <h2>Charge horaire des Enseignants (<code>fn_charge_horaire_ens</code>)</h2>
        <div class="table-responsive">
            <table class="data-table compact">
                <thead><tr><th>Enseignant</th><th>Statut</th><th>S&eacute;ances</th><th>Charge / Max</th></tr></thead>
                <tbody>
                    <?php foreach ($roleData['charges'] as $ch): ?>
                    <tr>
                        <td><?= htmlspecialchars($ch['nom_complet']) ?></td>
                        <td><span class="badge-outline"><?= htmlspecialchars($ch['type_ens']) ?></span></td>
                        <td><?= (int) $ch['nb_seances'] ?></td>
                        <td><strong><?= htmlspecialchars($ch['charge_actuelle_heures']) ?>h</strong> / <?= htmlspecialchars($ch['charge_max_heures']) ?>h</td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>

    <div class="card">
        <h2>Journal d'Audit PL/SQL (<code>trg_seance_audit</code>)</h2>
        <div class="table-responsive">
            <table class="data-table compact">
                <thead><tr><th>Date</th><th>Action</th><th>S&eacute;ance</th><th>D&eacute;tails</th></tr></thead>
                <tbody>
                    <?php if (empty($roleData['audits'])): ?>
                        <tr><td colspan="4" class="muted">Aucune modification enregistr&eacute;e pour le moment.</td></tr>
                    <?php else: foreach ($roleData['audits'] as $a): ?>
                        <tr>
                            <td><?= htmlspecialchars($a['date_fmt']) ?></td>
                            <td><span class="badge"><?= htmlspecialchars($a['action_type']) ?></span></td>
                            <td>#<?= (int) $a['id_seance'] ?></td>
                            <td><?= htmlspecialchars($a['details']) ?></td>
                        </tr>
                    <?php endforeach; endif; ?>
                </tbody>
            </table>
        </div>
    </div>
</section>

<?php elseif ($user['role'] === 'ENSEIGNANT' && !empty($roleData['ma_charge'])): ?>
<section class="card">
    <h2>Mon Espace Enseignant — <?= htmlspecialchars($roleData['ma_charge']['nom_complet']) ?></h2>
    <p>Charge actuelle : <strong><?= htmlspecialchars($roleData['ma_charge']['charge_actuelle_heures']) ?>h</strong> / <?= htmlspecialchars($roleData['ma_charge']['charge_max_heures']) ?>h max &bull; <strong><?= (int) $roleData['ma_charge']['nb_seances'] ?> s&eacute;ances</strong> cette semaine.</p>
    <table class="data-table compact">
        <thead><tr><th>Jour</th><th>Horaire</th><th>Type</th><th>Module</th><th>Cible</th><th>Salle</th></tr></thead>
        <tbody>
            <?php foreach ($roleData['mes_seances'] as $s): ?>
            <tr>
                <td><?= htmlspecialchars($s['jour_semaine']) ?></td>
                <td><?= htmlspecialchars($s['heure_debut_fmt']) ?> - <?= htmlspecialchars($s['heure_fin_fmt']) ?></td>
                <td><span class="badge"><?= htmlspecialchars($s['type_seance']) ?></span></td>
                <td><?= htmlspecialchars($s['code_mod']) ?> — <?= htmlspecialchars($s['nom_module']) ?></td>
                <td><?= htmlspecialchars($s['code_groupe'] ?: $s['code_niveau'] . ' (Promo)') ?></td>
                <td><?= htmlspecialchars($s['code_salle']) ?></td>
            </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</section>

<?php elseif ($user['role'] === 'ETUDIANT' && !empty($roleData['mon_groupe'])): ?>
<section class="card">
    <h2>Mon Espace &Eacute;tudiant — <?= htmlspecialchars($roleData['mon_groupe']['code_groupe']) ?></h2>
    <p>Fili&egrave;re : <strong><?= htmlspecialchars($roleData['mon_groupe']['nom_filiere']) ?></strong> &bull; Effectif de votre groupe : <strong><?= (int) $roleData['mon_groupe']['nb_inscrits'] ?> &eacute;tudiants</strong></p>
    <table class="data-table compact">
        <thead><tr><th>Code</th><th>Module</th><th>Coeff.</th><th>CM</th><th>TD</th><th>TP</th><th>Total (PL/SQL)</th></tr></thead>
        <tbody>
            <?php foreach ($roleData['mes_modules'] as $m): ?>
            <tr>
                <td><code><?= htmlspecialchars($m['code_mod']) ?></code></td>
                <td><?= htmlspecialchars($m['intitule']) ?></td>
                <td><?= htmlspecialchars($m['coefficient']) ?></td>
                <td><?= htmlspecialchars($m['vol_cm']) ?>h</td>
                <td><?= htmlspecialchars($m['vol_td']) ?>h</td>
                <td><?= htmlspecialchars($m['vol_tp']) ?>h</td>
                <td><strong><?= htmlspecialchars($m['total_h']) ?>h</strong></td>
            </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
</section>
<?php endif; ?>

<script>
const cycleLabels = <?= json_encode(array_column($cycles, 'libelle_cycle')) ?>;
const cycleData   = <?= json_encode(array_map('intval', array_column($cycles, 'nb_etudiants'))) ?>;
const filLabels   = <?= json_encode(array_column($filieres, 'code_filiere')) ?>;
const filData     = <?= json_encode(array_map('intval', array_column($filieres, 'nb_etudiants'))) ?>;
</script>
<script src="/assets/js/dashboard.js"></script>
<?php include __DIR__ . '/../includes/footer.php'; ?>
