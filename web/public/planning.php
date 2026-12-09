<?php
require_once __DIR__ . '/../config/db.php';
$user = require_auth();

$groupes     = db_fetch_all("SELECT id_groupe, code_groupe, id_niveau FROM GROUPE ORDER BY code_groupe");
$enseignants = db_fetch_all("SELECT id_ens, nom || ' ' || prenom AS nom_complet FROM ENSEIGNANT ORDER BY nom");
$salles      = db_fetch_all("SELECT id_salle, code_salle, type_salle FROM SALLE ORDER BY code_salle");
$filieres    = db_fetch_all("SELECT code_filiere, nom_filiere FROM FILIERE ORDER BY code_filiere");

$filterType = $_GET['by'] ?? ($user['role'] === 'ETUDIANT' ? 'groupe' : ($user['role'] === 'ENSEIGNANT' ? 'ens' : 'all'));
$filterVal  = $_GET['val'] ?? ($user['role'] === 'ETUDIANT' ? (string) $user['id_groupe'] : ($user['role'] === 'ENSEIGNANT' ? (string) $user['id_ens'] : ''));

$where  = [];
$params = [];

if ($filterType === 'groupe' && $filterVal !== '') {
    $gInfo = db_fetch_one("SELECT id_niveau FROM GROUPE WHERE id_groupe = :idg", [':idg' => (int) $filterVal]);
    $idNiv = $gInfo ? (int) $gInfo['id_niveau'] : 0;
    $where[] = "(id_groupe = :idg OR (type_seance = 'CM' AND id_niveau_cible = :idn))";
    $params[':idg'] = (int) $filterVal;
    $params[':idn'] = $idNiv;
} elseif ($filterType === 'ens' && $filterVal !== '') {
    $where[] = "id_ens = :ide";
    $params[':ide'] = (int) $filterVal;
} elseif ($filterType === 'salle' && $filterVal !== '') {
    $where[] = "id_salle = :ids";
    $params[':ids'] = (int) $filterVal;
} elseif ($filterType === 'filiere' && $filterVal !== '') {
    $where[] = "code_filiere = :cf";
    $params[':cf'] = $filterVal;
}

$sql = "SELECT * FROM v_planning_complet"
     . ($where ? " WHERE " . implode(" AND ", $where) : "")
     . " ORDER BY ordre_jour, heure_debut";
$seances = db_fetch_all($sql, $params);

include __DIR__ . '/../includes/header.php';
?>
<section class="page-header">
    <div>
        <h1>Plannings Hebdomadaires</h1>
        <p>Consultation des s&eacute;ances (CM, TD, TP) par groupe, enseignant, salle ou fili&egrave;re</p>
    </div>
</section>

<section class="card">
    <form method="get" class="filter-bar">
        <div class="form-group">
            <label for="by">Axe de filtrage</label>
            <select name="by" id="by" onchange="this.form.submit()">
                <option value="all" <?= $filterType === 'all' ? 'selected' : '' ?>>Tout l'institut</option>
                <option value="groupe" <?= $filterType === 'groupe' ? 'selected' : '' ?>>Par Groupe</option>
                <option value="ens" <?= $filterType === 'ens' ? 'selected' : '' ?>>Par Enseignant</option>
                <option value="salle" <?= $filterType === 'salle' ? 'selected' : '' ?>>Par Salle</option>
                <option value="filiere" <?= $filterType === 'filiere' ? 'selected' : '' ?>>Par Fili&egrave;re</option>
            </select>
        </div>

        <?php if ($filterType !== 'all'): ?>
        <div class="form-group">
            <label for="val">S&eacute;lection</label>
            <select name="val" id="val" onchange="this.form.submit()">
                <option value="">-- Choisir --</option>
                <?php if ($filterType === 'groupe'): foreach ($groupes as $g): ?>
                    <option value="<?= (int) $g['id_groupe'] ?>" <?= $filterVal == $g['id_groupe'] ? 'selected' : '' ?>>
                        <?= htmlspecialchars($g['code_groupe']) ?>
                    </option>
                <?php endforeach; elseif ($filterType === 'ens'): foreach ($enseignants as $e): ?>
                    <option value="<?= (int) $e['id_ens'] ?>" <?= $filterVal == $e['id_ens'] ? 'selected' : '' ?>>
                        <?= htmlspecialchars($e['nom_complet']) ?>
                    </option>
                <?php endforeach; elseif ($filterType === 'salle'): foreach ($salles as $s): ?>
                    <option value="<?= (int) $s['id_salle'] ?>" <?= $filterVal == $s['id_salle'] ? 'selected' : '' ?>>
                        <?= htmlspecialchars($s['code_salle'] . ' (' . $s['type_salle'] . ')') ?>
                    </option>
                <?php endforeach; elseif ($filterType === 'filiere'): foreach ($filieres as $f): ?>
                    <option value="<?= htmlspecialchars($f['code_filiere']) ?>" <?= $filterVal === $f['code_filiere'] ? 'selected' : '' ?>>
                        <?= htmlspecialchars($f['code_filiere'] . ' — ' . $f['nom_filiere']) ?>
                    </option>
                <?php endforeach; endif; ?>
            </select>
        </div>
        <?php endif; ?>
    </form>

    <div class="table-responsive">
        <table class="data-table">
            <thead>
                <tr>
                    <th>Jour</th>
                    <th>Horaire</th>
                    <th>Type</th>
                    <th>Module</th>
                    <th>Enseignant</th>
                    <th>Cible (Groupe / Promo)</th>
                    <th>Salle (Cap.)</th>
                </tr>
            </thead>
            <tbody>
                <?php if (empty($seances)): ?>
                    <tr><td colspan="7" class="muted">Aucune s&eacute;ance trouv&eacute;e pour ce filtre.</td></tr>
                <?php else: foreach ($seances as $s): ?>
                    <tr>
                        <td><strong><?= htmlspecialchars($s['jour_semaine']) ?></strong></td>
                        <td><?= htmlspecialchars($s['heure_debut_fmt']) ?> - <?= htmlspecialchars($s['heure_fin_fmt']) ?></td>
                        <td><span class="badge type-<?= strtolower($s['type_seance']) ?>"><?= htmlspecialchars($s['type_seance']) ?></span></td>
                        <td><code><?= htmlspecialchars($s['code_mod']) ?></code> <?= htmlspecialchars($s['nom_module']) ?></td>
                        <td><?= htmlspecialchars($s['nom_enseignant']) ?></td>
                        <td><?= htmlspecialchars($s['code_groupe'] ?: $s['code_niveau'] . ' (Promo)') ?></td>
                        <td><?= htmlspecialchars($s['code_salle']) ?> <small class="muted">(<?= (int) $s['effectif_concerne'] ?>/<?= (int) $s['capacite'] ?>)</small></td>
                    </tr>
                <?php endforeach; endif; ?>
            </tbody>
        </table>
    </div>
</section>
<?php include __DIR__ . '/../includes/footer.php'; ?>
