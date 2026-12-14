<?php
require_once __DIR__ . '/config.php';

// Funcoes utilitarias compativeis com PHP 5.4.
function h($value) {
    if ($value === null) { $value = ''; }
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}
function brl($value) {
    return 'R$ ' . number_format((float)$value, 2, ',', '.');
}
function url($path = '') {
    if ($path === null) { $path = ''; }
    return rtrim(BASE_URL, '/') . '/' . ltrim($path, '/');
}
function redirect($path) {
    header('Location: ' . url($path));
    exit;
}
function flash($message, $type = 'success') {
    if ($type === null || $type === '') { $type = 'success'; }
    $_SESSION['flash'] = array('message' => $message, 'type' => $type);
}
function take_flash() {
    $flash = isset($_SESSION['flash']) ? $_SESSION['flash'] : null;
    unset($_SESSION['flash']);
    return $flash;
}
function poison_hash_equals($known, $user) {
    $known = (string)$known;
    $user = (string)$user;
    if (function_exists('hash_equals')) { return hash_equals($known, $user); }
    if (strlen($known) !== strlen($user)) { return false; }
    $difference = 0;
    $length = strlen($known);
    for ($i = 0; $i < $length; $i++) {
        $difference |= ord($known[$i]) ^ ord($user[$i]);
    }
    return $difference === 0;
}
function csrf_token() {
    if (empty($_SESSION['csrf'])) {
        $bytes = false;
        $strong = false;
        if (function_exists('openssl_random_pseudo_bytes')) {
            $bytes = openssl_random_pseudo_bytes(32, $strong);
        }
        if ($bytes !== false && $strong) {
            $_SESSION['csrf'] = bin2hex($bytes);
        } else {
            // Alternativa para servidores locais sem OpenSSL.
            $_SESSION['csrf'] = hash('sha256', uniqid('', true) . mt_rand() . session_id());
        }
    }
    return $_SESSION['csrf'];
}
function verify_csrf() {
    if (isset($_SERVER['REQUEST_METHOD']) && $_SERVER['REQUEST_METHOD'] === 'POST') {
        $sessionToken = isset($_SESSION['csrf']) ? $_SESSION['csrf'] : '';
        $postedToken = isset($_POST['csrf']) ? $_POST['csrf'] : '';
        if (!poison_hash_equals($sessionToken, $postedToken)) {
            if (!headers_sent()) { header('HTTP/1.1 419 Sessao expirada'); }
            exit('Sessao expirada. Atualize a pagina e tente novamente.');
        }
    }
}
function is_admin() {
    return !empty($_SESSION['admin_logged']);
}
function require_admin() {
    if (!is_admin()) { redirect('admin/login.php'); }
}
function db_error_message($e) {
    if ($e instanceof mysqli_sql_exception && (int)$e->getCode() === 1062) {
        return 'Este cadastro ja existe. Confira documento, placa ou e-mail.';
    }
    return 'Nao foi possivel concluir a operacao. Confira os dados e se o banco foi importado corretamente.';
}
function db_rows($result) {
    $rows = array();
    if ($result) {
        while ($row = $result->fetch_assoc()) { $rows[] = $row; }
    }
    return $rows;
}
function fetch_all($stmt) {
    $rows = array();
    $metadata = $stmt->result_metadata();
    if (!$metadata) { return $rows; }
    $fields = $metadata->fetch_fields();
    $values = array();
    $bind = array();
    foreach ($fields as $field) {
        $values[$field->name] = null;
        $bind[] = &$values[$field->name];
    }
    call_user_func_array(array($stmt, 'bind_result'), $bind);
    while ($stmt->fetch()) {
        $copy = array();
        foreach ($values as $key => $value) { $copy[$key] = $value; }
        $rows[] = $copy;
    }
    $metadata->free();
    return $rows;
}
function stmt_fetch_assoc($stmt) {
    $rows = fetch_all($stmt);
    return isset($rows[0]) ? $rows[0] : false;
}
function setting($key, $default) {
    return isset($_ENV[$key]) ? $_ENV[$key] : $default;
}
