<?php
declare(strict_types=1);

if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

/**
 * Returns a shared Oracle OCI8 connection using container environment variables.
 */
function get_oracle_connection()
{
    static $conn = null;
    if ($conn !== null) {
        return $conn;
    }

    $host    = getenv('ORACLE_HOST') ?: 'oracle-db';
    $port    = getenv('ORACLE_PORT') ?: '1521';
    $service = getenv('ORACLE_SERVICE') ?: 'FREEPDB1';
    $user    = getenv('ORACLE_USER') ?: 'issat';
    $pass    = getenv('ORACLE_PASS') ?: 'issat_password';

    $tns = "(DESCRIPTION=(ADDRESS=(PROTOCOL=TCP)(HOST={$host})(PORT={$port}))(CONNECT_DATA=(SERVICE_NAME={$service})))";
    $conn = @oci_connect($user, $pass, $tns, 'AL32UTF8');

    if (!$conn) {
        $err = oci_error();
        throw new RuntimeException('Erreur de connexion Oracle : ' . ($err['message'] ?? 'Inconnue'));
    }

    return $conn;
}

/**
 * Executes a SELECT query and returns all rows as associative arrays (lowercase keys).
 */
function db_fetch_all(string $sql, array $params = []): array
{
    $conn = get_oracle_connection();
    $stid = oci_parse($conn, $sql);
    if (!$stid) {
        $err = oci_error($conn);
        throw new RuntimeException($err['message'] ?? 'Erreur SQL parse');
    }

    foreach ($params as $key => $val) {
        oci_bind_by_name($stid, $key, $params[$key]);
    }

    if (!@oci_execute($stid)) {
        $err = oci_error($stid);
        oci_free_statement($stid);
        throw new RuntimeException($err['message'] ?? 'Erreur SQL execute');
    }

    $rows = [];
    while ($row = oci_fetch_assoc($stid)) {
        $rows[] = array_change_key_case($row, CASE_LOWER);
    }
    oci_free_statement($stid);
    return $rows;
}

/**
 * Executes a SELECT query and returns the first row or null.
 */
function db_fetch_one(string $sql, array $params = []): ?array
{
    $rows = db_fetch_all($sql, $params);
    return $rows[0] ?? null;
}

/**
 * Formats an Oracle ORA- error message cleanly for the UI.
 */
function format_oracle_error(string $raw): string
{
    if (preg_match('/ORA-20\d{3}:\s*(.+?)(?:\n|ORA-|$)/s', $raw, $m)) {
        return trim($m[1]);
    }
    return trim($raw);
}

/**
 * Requires an authenticated user; optionally restricts to specific roles.
 */
function require_auth(array $allowedRoles = []): array
{
    if (empty($_SESSION['user'])) {
        header('Location: /index.php');
        exit;
    }
    $user = $_SESSION['user'];
    if ($allowedRoles && !in_array($user['role'], $allowedRoles, true)) {
        http_response_code(403);
        include __DIR__ . '/../includes/header.php';
        echo '<div class="card alert-error"><h2>Acces refuse (403)</h2><p>Votre role (<strong>'
            . htmlspecialchars($user['role']) . '</strong>) n\'a pas acces a cette section.</p>'
            . '<a class="btn btn-primary" href="/dashboard.php">Retour au tableau de bord</a></div>';
        include __DIR__ . '/../includes/footer.php';
        exit;
    }
    return $user;
}
