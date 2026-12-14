<?php
// Configuracao compativel com PHP 5.4+ (USBWebserver 8.6 tradicional).
if (session_status() !== PHP_SESSION_ACTIVE) {
    session_start();
}

define('DB_HOST', 'localhost');
define('DB_USER', 'root');
define('DB_PASS', 'usbw'); // Senha padrao do USBWebserver original.
define('DB_NAME', 'poison_estetica');
define('DB_PORT', 3307); // Confira a porta na aba Settings do USBWebserver.

$scriptName = isset($_SERVER['SCRIPT_NAME']) ? $_SERVER['SCRIPT_NAME'] : '/';
$scriptPath = str_replace('\\', '/', dirname($scriptName));
$parts = array_values(array_filter(explode('/', trim($scriptPath, '/'))));
if (count($parts) > 0 && end($parts) === 'admin') {
    array_pop($parts);
}
define('BASE_URL', '/' . implode('/', $parts));

define('ADMIN_USER', 'admin');
// Hash bcrypt original. PHP 5.4 pode valida-lo com crypt(); versões novas usam password_verify().
define('ADMIN_PASSWORD_HASH', '$2y$12$R8tL89KxIPqCNx.F/XiGBeuPxRE6..trDRnxi.tRcONrs7/p3304i');
define('WHATSAPP_NUMBER', '');

if (function_exists('mysqli_report')) {
    mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
}

function db() {
    static $connection = null;
    if ($connection instanceof mysqli) {
        return $connection;
    }
    $connection = new mysqli(DB_HOST, DB_USER, DB_PASS, DB_NAME, DB_PORT);
    if ($connection->connect_error) {
        throw new Exception('Falha ao conectar ao MySQL: ' . $connection->connect_error);
    }
    $connection->set_charset('utf8mb4');
    return $connection;
}
