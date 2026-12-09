<?php
require_once __DIR__ . '/../config/db.php';

if (!empty($_SESSION['user'])) {
    header('Location: /dashboard.php');
    exit;
}

$error = null;

function login_user_by_username(string $username, ?string $password = null): ?string
{
    $sql = "SELECT u.id_user, u.username, u.password_hash, u.nom_complet, u.role, u.id_ens, u.id_etu,
                   e.id_groupe
              FROM UTILISATEUR u
              LEFT JOIN ETUDIANT e ON u.id_etu = e.id_etu
             WHERE u.username = :uname AND u.actif = 1";
    $user = db_fetch_one($sql, [':uname' => $username]);

    if (!$user) {
        return 'Identifiant introuvable ou compte inactif.';
    }
    if ($password !== null) {
        $hash = strtoupper(hash('sha256', $password));
        if ($hash !== strtoupper($user['password_hash'])) {
            return 'Mot de passe incorrect.';
        }
    }

    $_SESSION['user'] = [
        'id_user'     => (int) $user['id_user'],
        'username'    => $user['username'],
        'nom_complet' => $user['nom_complet'],
        'role'        => $user['role'],
        'id_ens'      => $user['id_ens'] ? (int) $user['id_ens'] : null,
        'id_etu'      => $user['id_etu'] ? (int) $user['id_etu'] : null,
        'id_groupe'   => $user['id_groupe'] ? (int) $user['id_groupe'] : null,
    ];
    header('Location: /dashboard.php');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    try {
        if (!empty($_POST['demo_username'])) {
            $error = login_user_by_username(trim($_POST['demo_username']), null);
        } else {
            $uname = trim($_POST['username'] ?? '');
            $pwd   = $_POST['password'] ?? '';
            $error = login_user_by_username($uname, $pwd);
        }
    } catch (Throwable $e) {
        $error = $e->getMessage();
    }
}

include __DIR__ . '/../includes/header.php';
?>
<div class="login-wrapper">
    <div class="login-card">
        <div class="login-header">
            <span class="brand-badge">ISSAT Sousse</span>
            <h1>Gestion des Enseignements &amp; Effectifs</h1>
            <p>Base de donn&eacute;es Oracle 23ai &amp; Logique PL/SQL</p>
        </div>

        <?php if ($error): ?>
            <div class="alert alert-error"><?= htmlspecialchars($error) ?></div>
        <?php endif; ?>

        <form method="post" class="login-form">
            <div class="form-group">
                <label for="username">Identifiant</label>
                <input type="text" id="username" name="username" placeholder="ex: admin, ens_haddad, etu_yassin" required>
            </div>
            <div class="form-group">
                <label for="password">Mot de passe</label>
                <input type="password" id="password" name="password" placeholder="••••••••" required>
            </div>
            <button type="submit" class="btn btn-primary btn-block">Se connecter</button>
        </form>

        <div class="demo-divider"><span>Ou acces rapide par role (Demo)</span></div>

        <div class="demo-roles">
            <form method="post">
                <input type="hidden" name="demo_username" value="admin">
                <button type="submit" class="demo-btn">
                    <span class="role-pill role-admin">ADMIN</span>
                    <strong>Direction / Scolarite</strong>
                    <small>Effectifs complets, Planification PL/SQL, Conflits &amp; Audit</small>
                </button>
            </form>
            <form method="post">
                <input type="hidden" name="demo_username" value="ens_haddad">
                <button type="submit" class="demo-btn">
                    <span class="role-pill role-enseignant">ENSEIGNANT</span>
                    <strong>Dr. Omar HADDAD</strong>
                    <small>Planning personnel, Charge horaire, Salles &amp; Stats</small>
                </button>
            </form>
            <form method="post">
                <input type="hidden" name="demo_username" value="etu_yassin">
                <button type="submit" class="demo-btn">
                    <span class="role-pill role-etudiant">ETUDIANT</span>
                    <strong>Yassin (LSI-A2-G1)</strong>
                    <small>Emploi du temps du groupe, Modules &amp; Apercu ISSAT</small>
                </button>
            </form>
        </div>
    </div>
</div>
<?php include __DIR__ . '/../includes/footer.php'; ?>
