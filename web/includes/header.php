<?php
$currentUser = $_SESSION['user'] ?? null;
$currentPage = basename($_SERVER['PHP_SELF']);
?>
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>ISSAT Sousse — Gestion des Enseignements</title>
    <link rel="stylesheet" href="/assets/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.3/dist/chart.umd.min.js"></script>
</head>
<body>
<?php if ($currentUser): ?>
<header class="topbar">
    <div class="topbar-brand">
        <span class="brand-badge">ISSAT Sousse</span>
        <span class="brand-sub">Portail Enseignements &amp; Effectifs (Oracle PL/SQL)</span>
    </div>
    <nav class="topbar-nav">
        <a href="/dashboard.php" class="<?= $currentPage === 'dashboard.php' ? 'active' : '' ?>">Tableau de bord</a>
        <a href="/planning.php" class="<?= $currentPage === 'planning.php' ? 'active' : '' ?>">Plannings</a>
        <?php if ($currentUser['role'] === 'ADMIN'): ?>
            <a href="/seances.php" class="<?= $currentPage === 'seances.php' ? 'active' : '' ?>">Planifier (PL/SQL)</a>
        <?php endif; ?>
    </nav>
    <div class="topbar-user">
        <span class="role-pill role-<?= strtolower($currentUser['role']) ?>">
            <?= htmlspecialchars($currentUser['role']) ?>
        </span>
        <span class="user-name"><?= htmlspecialchars($currentUser['nom_complet']) ?></span>
        <a href="/logout.php" class="btn btn-ghost btn-sm">Deconnexion</a>
    </div>
</header>
<?php endif; ?>
<main class="container">
