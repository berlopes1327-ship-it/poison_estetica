<?php
// Execute somente pelo terminal: php create_admin.php
if (PHP_SAPI !== 'cli') { http_response_code(404); exit; }
$config = require __DIR__ . '/config.php';
$dsn = 'mysql:host=' . $config['db_host'] . ';port=' . $config['db_port'] . ';dbname=' . $config['db_name'] . ';charset=utf8mb4';
try {
    $pdo = new PDO($dsn, $config['db_user'], $config['db_pass'], array(PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION));
    echo "Nome completo: "; $name = trim(fgets(STDIN));
    echo "Usuario: "; $user = trim(fgets(STDIN));
    echo "E-mail (opcional): "; $email = trim(fgets(STDIN));
    echo "Senha (minimo 10 caracteres): "; $password = trim(fgets(STDIN));
    if ($name === '' || $user === '' || strlen($password) < 10) { fwrite(STDERR, "Dados invalidos. A senha deve ter pelo menos 10 caracteres.\n"); exit(1); }
    if (function_exists('password_hash')) {
        $hash = password_hash($password, PASSWORD_DEFAULT);
    } else {
        if (!function_exists('openssl_random_pseudo_bytes')) throw new Exception('OpenSSL e necessario nesta versao antiga do PHP.');
        $strong = false;
        $saltBytes = openssl_random_pseudo_bytes(16, $strong);
        if ($saltBytes === false || !$strong) throw new Exception('Nao foi possivel gerar sal criptografico.');
        $salt = '$2y$10$' . strtr(substr(base64_encode($saltBytes), 0, 22), '+', '.');
        $hash = crypt($password, $salt);
        if (strpos($hash, '$2y$') !== 0 && strpos($hash, '$2a$') !== 0) throw new Exception('Esta instalacao PHP nao oferece bcrypt. Atualize o PHP.');
    }
    $stmt = $pdo->prepare("INSERT INTO administradores(nome,usuario,email,senha_hash,nivel_acesso,ativo) VALUES(?,?,?,?, 'administrador',1)");
    $stmt->execute(array($name, $user, $email === '' ? null : $email, $hash));
    echo "Administrador criado com sucesso.\n";
} catch (Exception $e) {
    fwrite(STDERR, "Nao foi possivel criar o administrador: " . $e->getMessage() . "\n");
    exit(1);
}
