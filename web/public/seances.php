<?php
require_once __DIR__ . '/../config/db.php';
$user = require_auth(['ADMIN']);

$message = null;
$error   = null;
$sallesLibres = null;

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $action = $_POST['action'] ?? '';
    $conn = get_oracle_connection();

    if ($action === 'ajouter') {
        $idModule   = (int) $_POST['id_module'];
        $typeSeance = $_POST['type_seance'];
        $idEns      = (int) $_POST['id_ens'];
        $idSalle    = (int) $_POST['id_salle'];
        $idGroupe   = !empty($_POST['id_groupe']) ? (int) $_POST['id_groupe'] : null;
        $idNiveau   = !empty($_POST['id_niveau']) ? (int) $_POST['id_niveau'] : null;
        $jour       = $_POST['jour_semaine'];
        $hDebut     = (int) $_POST['heure_debut'];
        $hFin       = (int) $_POST['heure_fin'];
        $newId      = 0;

        $plsql = "BEGIN pkg_gestion_enseignements.pr_ajouter_seance(
                    :p_mod, :p_type, :p_ens, :p_salle, :p_grp, :p_niv, :p_jour, :p_hd, :p_hf, :p_id
                  ); END;";
        $stid = oci_parse($conn, $plsql);
        oci_bind_by_name($stid, ':p_mod',   $idModule);
        oci_bind_by_name($stid, ':p_type',  $typeSeance);
        oci_bind_by_name($stid, ':p_ens',   $idEns);
        oci_bind_by_name($stid, ':p_salle', $idSalle);
        oci_bind_by_name($stid, ':p_grp',   $idGroupe);
        oci_bind_by_name($stid, ':p_niv',   $idNiveau);
        oci_bind_by_name($stid, ':p_jour',  $jour);
        oci_bind_by_name($stid, ':p_hd',    $hDebut);
        oci_bind_by_name($stid, ':p_hf',    $hFin);
        oci_bind_by_name($stid, ':p_id',    $newId, 32, SQLT_INT);

        if (@oci_execute($stid)) {
            $message = "Seance #$newId ajoutee avec succes via PL/SQL (tous les controles d'integrite valides).";
        } else {
            $err = oci_error($stid);
            $error = format_oracle_error($err['message'] ?? 'Erreur PL/SQL');
        }
        oci_free_statement($stid);

    } elseif ($action === 'supprimer') {
        $idSeance = (int) $_POST['id_seance'];
        $stid = oci_parse($conn, "BEGIN pkg_gestion_enseignements.pr_supprimer_seance(:id); END;");
        oci_bind_by_name($stid, ':id', $idSeance);
        if (@oci_execute($stid)) {
            $message = "Seance #$idSeance supprimee (trace enregistree dans AUDIT_SEANCE).";
        } else {
            $err = oci_error($stid);
            $error = format_oracle_error($err['message'] ?? 'Erreur suppression');
        }
        oci_free_statement($stid);

    } elseif ($action === 'salles_libres') {
        $jour   = $_POST['jour_check'];
        $hDebut = (int) $_POST['hd_check'];
        $hFin   = (int) $_POST['hf_check'];

        $cur = oci_new_cursor($conn);
        $stid = oci_parse($conn, "BEGIN pkg_gestion_enseignements.pr_get_salles_libres(:jour, :hd, :hf, :cur); END;");
        oci_bind_by_name($stid, ':jour', $jour);
        oci_bind_by_name($stid, ':hd',   $hDebut);
        oci_bind_by_name($stid, ':hf',   $hFin);
        oci_bind_by_name($stid, ':cur',  $cur, -1, OCI_B_CURSOR);

        if (@oci_execute($stid) && @oci_execute($cur)) {
            $sallesLibres = [];
            while ($row = oci_fetch_assoc($cur)) {
                $sallesLibres[] = array_change_key_case($row, CASE_LOWER);
            }
        }
        oci_free_statement($cur);
        oci_free_statement($stid);
    }
}

$modules     = db_fetch_all("SELECT id_module, code_mod, intitule FROM MODULE ORDER BY code_mod");
$enseignants = db_fetch_all("SELECT id_ens, nom || ' ' || prenom AS nom_complet FROM ENSEIGNANT ORDER BY nom");
$salles      = db_fetch_all("SELECT id_salle, code_salle, type_salle, capacite FROM SALLE ORDER BY code_salle");
$groupes     = db_fetch_all("SELECT id_groupe, code_groupe, effectif_prevu FROM GROUPE ORDER BY code_groupe");
$niveaux     = db_fetch_all("SELECT id_niveau, code_niveau FROM NIVEAU ORDER BY code_niveau");
$seances     = db_fetch_all("SELECT * FROM v_planning_complet ORDER BY ordre_jour, heure_debut");

$creneaux = [
    ['510', '600', '08:30 - 10:00'],
    ['615', '705', '10:15 - 11:45'],
    ['780', '870', '13:00 - 14:30'],
    ['885', '975', '14:45 - 16:15'],
];

include __DIR__ . '/../includes/header.php';
?>
<section class="page-header">
    <div>
        <h1>Planification PL/SQL (Admin)</h1>
        <p>Ex&eacute;cution directe de <code>pkg_gestion_enseignements</code> avec d&eacute;tection automatique des conflits, capacit&eacute; et type de salle</p>
    </div>
</section>

<?php if ($message): ?>
    <div class="alert alert-success"><?= htmlspecialchars($message) ?></div>
<?php endif; ?>
<?php if ($error): ?>
    <div class="alert alert-error"><strong>Blocage Trigger / PL/SQL :</strong> <?= htmlspecialchars($error) ?></div>
<?php endif; ?>

<section class="grid-2">
    <div class="card">
        <h2>Ajouter une s&eacute;ance (<code>pr_ajouter_seance</code>)</h2>
        <form method="post" class="stack-form">
            <input type="hidden" name="action" value="ajouter">
            <div class="form-row">
                <div class="form-group">
                    <label>Module</label>
                    <select name="id_module" required>
                        <?php foreach ($modules as $m): ?>
                            <option value="<?= (int) $m['id_module'] ?>"><?= htmlspecialchars($m['code_mod'] . ' - ' . $m['intitule']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="form-group">
                    <label>Type</label>
                    <select name="type_seance" id="type_seance" onchange="toggleTarget()">
                        <option value="TP">TP (Labo / Spec)</option>
                        <option value="TD">TD (Groupe)</option>
                        <option value="CM">CM (Promotion)</option>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Enseignant</label>
                    <select name="id_ens" required>
                        <?php foreach ($enseignants as $e): ?>
                            <option value="<?= (int) $e['id_ens'] ?>"><?= htmlspecialchars($e['nom_complet']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="form-group">
                    <label>Salle</label>
                    <select name="id_salle" required>
                        <?php foreach ($salles as $s): ?>
                            <option value="<?= (int) $s['id_salle'] ?>">
                                <?= htmlspecialchars($s['code_salle'] . ' [' . $s['type_salle'] . ', ' . $s['capacite'] . 'p]') ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group" id="grp_box">
                    <label>Groupe (pour TD/TP)</label>
                    <select name="id_groupe">
                        <?php foreach ($groupes as $g): ?>
                            <option value="<?= (int) $g['id_groupe'] ?>"><?= htmlspecialchars($g['code_groupe'] . ' (' . $g['effectif_prevu'] . 'p)') ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="form-group" id="niv_box" style="display:none;">
                    <label>Niveau / Promotion (pour CM)</label>
                    <select name="id_niveau">
                        <?php foreach ($niveaux as $n): ?>
                            <option value="<?= (int) $n['id_niveau'] ?>"><?= htmlspecialchars($n['code_niveau']) ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Jour</label>
                    <select name="jour_semaine">
                        <?php foreach (['LUNDI','MARDI','MERCREDI','JEUDI','VENDREDI','SAMEDI'] as $j): ?>
                            <option value="<?= $j ?>"><?= $j ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <div class="form-group">
                    <label>Cr&eacute;neau</label>
                    <select onchange="setSlot(this.value)">
                        <?php foreach ($creneaux as $c): ?>
                            <option value="<?= $c[0] . '-' . $c[1] ?>"><?= $c[2] ?></option>
                        <?php endforeach; ?>
                    </select>
                    <input type="hidden" name="heure_debut" id="heure_debut" value="510">
                    <input type="hidden" name="heure_fin" id="heure_fin" value="600">
                </div>
            </div>

            <button type="submit" class="btn btn-primary">Planifier via PL/SQL</button>
        </form>
    </div>

    <div class="card">
        <h2>Salles libres sur un cr&eacute;neau (<code>SYS_REFCURSOR</code>)</h2>
        <form method="post" class="filter-bar">
            <input type="hidden" name="action" value="salles_libres">
            <div class="form-group">
                <label>Jour</label>
                <select name="jour_check">
                    <?php foreach (['LUNDI','MARDI','MERCREDI','JEUDI','VENDREDI','SAMEDI'] as $j): ?>
                        <option value="<?= $j ?>"><?= $j ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="form-group">
                <label>Cr&eacute;neau</label>
                <select onchange="setCheckSlot(this.value)">
                    <?php foreach ($creneaux as $c): ?>
                        <option value="<?= $c[0] . '-' . $c[1] ?>"><?= $c[2] ?></option>
                    <?php endforeach; ?>
                </select>
                <input type="hidden" name="hd_check" id="hd_check" value="510">
                <input type="hidden" name="hf_check" id="hf_check" value="600">
            </div>
            <button type="submit" class="btn btn-secondary">Rechercher</button>
        </form>

        <?php if ($sallesLibres !== null): ?>
            <table class="data-table compact">
                <thead><tr><th>Salle</th><th>Type</th><th>Capacit&eacute;</th><th>B&acirc;timent</th></tr></thead>
                <tbody>
                    <?php foreach ($sallesLibres as $sl): ?>
                    <tr>
                        <td><strong><?= htmlspecialchars($sl['code_salle']) ?></strong></td>
                        <td><?= htmlspecialchars($sl['type_salle']) ?></td>
                        <td><?= (int) $sl['capacite'] ?></td>
                        <td><?= htmlspecialchars($sl['batiment']) ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        <?php else: ?>
            <p class="muted">Choisissez un jour et un cr&eacute;neau pour interroger <code>pr_get_salles_libres</code>.</p>
        <?php endif; ?>
    </div>
</section>

<section class="card">
    <h2>S&eacute;ances planifi&eacute;es (<?= count($seances) ?>)</h2>
    <div class="table-responsive">
        <table class="data-table compact">
            <thead><tr><th>ID</th><th>Jour</th><th>Horaire</th><th>Type</th><th>Module</th><th>Enseignant</th><th>Cible</th><th>Salle</th><th>Action</th></tr></thead>
            <tbody>
                <?php foreach ($seances as $s): ?>
                <tr>
                    <td>#<?= (int) $s['id_seance'] ?></td>
                    <td><?= htmlspecialchars($s['jour_semaine']) ?></td>
                    <td><?= htmlspecialchars($s['heure_debut_fmt']) ?>-<?= htmlspecialchars($s['heure_fin_fmt']) ?></td>
                    <td><span class="badge"><?= htmlspecialchars($s['type_seance']) ?></span></td>
                    <td><?= htmlspecialchars($s['code_mod']) ?></td>
                    <td><?= htmlspecialchars($s['nom_enseignant']) ?></td>
                    <td><?= htmlspecialchars($s['code_groupe'] ?: $s['code_niveau']) ?></td>
                    <td><?= htmlspecialchars($s['code_salle']) ?></td>
                    <td>
                        <form method="post" style="display:inline;">
                            <input type="hidden" name="action" value="supprimer">
                            <input type="hidden" name="id_seance" value="<?= (int) $s['id_seance'] ?>">
                            <button type="submit" class="btn btn-danger btn-sm">Supprimer</button>
                        </form>
                    </td>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</section>

<script>
function toggleTarget() {
    const t = document.getElementById('type_seance').value;
    document.getElementById('grp_box').style.display = (t === 'CM') ? 'none' : 'block';
    document.getElementById('niv_box').style.display = (t === 'CM') ? 'block' : 'none';
}
function setSlot(val) {
    const [d, f] = val.split('-');
    document.getElementById('heure_debut').value = d;
    document.getElementById('heure_fin').value = f;
}
function setCheckSlot(val) {
    const [d, f] = val.split('-');
    document.getElementById('hd_check').value = d;
    document.getElementById('hf_check').value = f;
}
</script>
<?php include __DIR__ . '/../includes/footer.php'; ?>
