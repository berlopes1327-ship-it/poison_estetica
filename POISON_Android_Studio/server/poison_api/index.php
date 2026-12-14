<?php
/**
 * POISON API REST para o aplicativo Android.
 * Requer PHP 7.4+ com extensao PDO MySQL e MySQL 5.6+ / MariaDB.
 */
$config = require __DIR__ . '/config.php';
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: ' . $config['cors_origin']);
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') { http_response_code(204); exit; }

function out($data, $code = 200) {
    http_response_code($code);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}
function input_json() {
    $raw = file_get_contents('php://input');
    $data = json_decode($raw, true);
    if (!is_array($data)) out(array('ok'=>false, 'message'=>'Corpo JSON invalido.'), 400);
    return $data;
}
function db() {
    static $pdo = null;
    global $config;
    if ($pdo) return $pdo;
    $dsn = 'mysql:host=' . $config['db_host'] . ';port=' . $config['db_port'] . ';dbname=' . $config['db_name'] . ';charset=utf8mb4';
    $pdo = new PDO($dsn, $config['db_user'], $config['db_pass'], array(
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        PDO::ATTR_EMULATE_PREPARES => false
    ));
    return $pdo;
}
function required_text($data, $key, $label, $max = 255) {
    $value = isset($data[$key]) ? trim((string)$data[$key]) : '';
    if ($value === '' || (function_exists('mb_strlen') ? mb_strlen($value, 'UTF-8') : strlen($value)) > $max) out(array('ok'=>false, 'message'=>'Informe ' . $label . ' corretamente.'), 422);
    return $value;
}
function optional_text($data, $key, $max = 255) {
    $value = isset($data[$key]) ? trim((string)$data[$key]) : '';
    return $value === '' ? null : (function_exists('mb_substr') ? mb_substr($value, 0, $max, 'UTF-8') : substr($value, 0, $max));
}
function secure_random_bytes($length) {
    if (function_exists('random_bytes')) return random_bytes($length);
    if (function_exists('openssl_random_pseudo_bytes')) {
        $strong = false;
        $bytes = openssl_random_pseudo_bytes($length, $strong);
        if ($bytes !== false && $strong) return $bytes;
    }
    throw new Exception('O servidor precisa de random_bytes() ou OpenSSL para gerar tokens seguros.');
}
function verify_admin_password($password, $hash) {
    if (function_exists('password_verify')) return password_verify($password, $hash);
    $candidate = crypt($password, $hash);
    if (function_exists('hash_equals')) return hash_equals($hash, $candidate);
    return $hash === $candidate;
}
function bearer_token() {
    $header = isset($_SERVER['HTTP_AUTHORIZATION']) ? $_SERVER['HTTP_AUTHORIZATION'] : '';
    if (!$header && function_exists('getallheaders')) {
        $headers = getallheaders();
        $header = isset($headers['Authorization']) ? $headers['Authorization'] : '';
    }
    return preg_match('/Bearer\s+(\S+)/i', $header, $m) ? $m[1] : '';
}
function require_admin($requiredLevel = null) {
    $token = bearer_token();
    if ($token === '') out(array('ok'=>false, 'message'=>'Acesso administrativo necessario.'), 401);
    $stmt = db()->prepare("SELECT a.id_administrador,a.nome,a.usuario,a.nivel_acesso
        FROM api_tokens t JOIN administradores a ON a.id_administrador=t.id_administrador
        WHERE t.token_hash=? AND t.expira_em>NOW() AND a.ativo=1 LIMIT 1");
    $stmt->execute(array(hash('sha256', $token)));
    $admin = $stmt->fetch();
    if (!$admin) out(array('ok'=>false, 'message'=>'Sessao administrativa expirada. Entre novamente.'), 401);
    if ($requiredLevel === 'administrador' && $admin['nivel_acesso'] !== 'administrador') {
        out(array('ok'=>false, 'message'=>'Esta operacao exige perfil de administrador.'), 403);
    }
    return $admin;
}
function get_or_create_client($pdo, $name, $phone, $email = null) {
    $stmt = $pdo->prepare('SELECT id_cliente FROM clientes WHERE telefone=? ORDER BY id_cliente DESC LIMIT 1');
    $stmt->execute(array($phone));
    $row = $stmt->fetch();
    if ($row) {
        $pdo->prepare('UPDATE clientes SET nome=?,email=COALESCE(?,email),status=\'ativo\' WHERE id_cliente=?')
            ->execute(array($name, $email, $row['id_cliente']));
        return (int)$row['id_cliente'];
    }
    $pdo->prepare('INSERT INTO clientes(nome,telefone,email,status) VALUES(?,?,?,\'ativo\')')
        ->execute(array($name, $phone, $email));
    return (int)$pdo->lastInsertId();
}
function get_or_create_vehicle($pdo, $clientId, $plate, $brand, $model) {
    $stmt = $pdo->prepare('SELECT id_veiculo,id_cliente FROM veiculos WHERE placa=? LIMIT 1');
    $stmt->execute(array($plate));
    $row = $stmt->fetch();
    if ($row) {
        if ((int)$row['id_cliente'] !== (int)$clientId) {
            out(array('ok'=>false, 'message'=>'Esta placa ja esta vinculada a outro cadastro. Fale com a POISON pelo WhatsApp.'), 409);
        }
        $pdo->prepare('UPDATE veiculos SET marca=?,modelo=?,status=\'ativo\' WHERE id_veiculo=?')
            ->execute(array($brand, $model, $row['id_veiculo']));
        return (int)$row['id_veiculo'];
    }
    $pdo->prepare('INSERT INTO veiculos(id_cliente,placa,marca,modelo,status) VALUES(?,?,?,?,\'ativo\')')
        ->execute(array($clientId, $plate, $brand, $model));
    return (int)$pdo->lastInsertId();
}

try {
    $route = isset($_GET['route']) ? $_GET['route'] : '';
    $method = $_SERVER['REQUEST_METHOD'];
    $pdo = db();

    // Diagnostico simples para confirmar conexao e quantidade de registros.
    // Esta rota tambem ajuda a identificar uma instalacao sem dados de catalogo.
    if ($route === 'catalog_status' && $method === 'GET') {
        $serviceCount = (int)$pdo->query("SELECT COUNT(*) FROM servicos WHERE status='ativo'")->fetchColumn();
        $productCount = (int)$pdo->query("SELECT COUNT(*) FROM produtos WHERE status='ativo' AND estoque>0")->fetchColumn();
        $categoryCount = (int)$pdo->query("SELECT COUNT(*) FROM categorias_servicos")->fetchColumn();
        out(array('ok'=>true, 'database'=>$config['db_name'], 'categorias'=>$categoryCount, 'servicos_ativos'=>$serviceCount, 'produtos_com_estoque'=>$productCount));
    }
    if ($route === 'services' && $method === 'GET') {
        // Compatibilidade com os dois esquemas POISON:
        // a versao original do site nao tinha categorias.status, servicos.exibir_site nem servicos.imagem.
        $rows = $pdo->query("SELECT s.id_servico,s.nome,s.descricao,s.duracao_minutos,s.valor_base,c.nome AS categoria
            FROM servicos s JOIN categorias_servicos c ON c.id_categoria=s.id_categoria
            WHERE s.status='ativo' ORDER BY c.nome,s.nome")->fetchAll();
        out(array('ok'=>true, 'data'=>$rows));
    }
    if ($route === 'categories' && $method === 'GET') {
        // A tabela de categorias da versao original nao possuia coluna status.
        $rows = $pdo->query("SELECT id_categoria,nome,descricao FROM categorias_servicos ORDER BY nome")->fetchAll();
        out(array('ok'=>true, 'data'=>$rows));
    }
    if ($route === 'offers' && $method === 'GET') {
        $combos = $pdo->query("SELECT id_combo,nome,descricao,preco_combo FROM combos WHERE status='ativo' AND (validade_inicio IS NULL OR validade_inicio<=CURRENT_DATE) AND (validade_fim IS NULL OR validade_fim>=CURRENT_DATE) ORDER BY nome")->fetchAll();
        $promotions = $pdo->query("SELECT id_promocao,nome,descricao,tipo_desconto,valor_desconto,data_inicio,data_fim FROM promocoes WHERE status='ativa' AND data_inicio<=CURRENT_DATE AND data_fim>=CURRENT_DATE ORDER BY data_fim")->fetchAll();
        out(array('ok'=>true, 'combos'=>$combos, 'promocoes'=>$promotions));
    }
    if ($route === 'products' && $method === 'GET') {
        $rows = $pdo->query("SELECT id_produto,nome,descricao,categoria,aroma,personalizavel,preco,estoque,imagem,status
            FROM produtos WHERE status='ativo' AND estoque>0 ORDER BY nome")->fetchAll();
        out(array('ok'=>true, 'data'=>$rows));
    }
    if ($route === 'appointment' && $method === 'POST') {
        $data = input_json();
        $name = required_text($data, 'nome', 'seu nome', 120);
        $phone = required_text($data, 'telefone', 'seu telefone', 20);
        $plate = strtoupper(preg_replace('/[^A-Z0-9]/', '', required_text($data, 'placa', 'a placa', 8)));
        $brand = required_text($data, 'marca', 'a marca do veiculo', 60);
        $model = required_text($data, 'modelo', 'o modelo do veiculo', 80);
        $date = required_text($data, 'data', 'a data (AAAA-MM-DD)', 10);
        $time = required_text($data, 'hora', 'o horario (HH:MM)', 5);
        if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $date) || !preg_match('/^\d{2}:\d{2}$/', $time)) out(array('ok'=>false,'message'=>'Data ou horario invalido.'), 422);
        $start = DateTime::createFromFormat('Y-m-d H:i', $date . ' ' . $time);
        if (!$start || $start->format('Y-m-d H:i') !== $date . ' ' . $time || $start <= new DateTime()) out(array('ok'=>false,'message'=>'Escolha uma data e horario futuros.'), 422);
        $ids = isset($data['servicos']) && is_array($data['servicos']) ? array_values(array_unique(array_map('intval', $data['servicos']))) : array();
        if (!$ids || count($ids) > 10 || min($ids) < 1) out(array('ok'=>false,'message'=>'Selecione pelo menos um servico.'), 422);
        $marks = implode(',', array_fill(0, count($ids), '?'));
        $stmt = $pdo->prepare("SELECT id_servico,nome,duracao_minutos,valor_base FROM servicos WHERE status='ativo' AND id_servico IN ($marks)");
        $stmt->execute($ids);
        $services = $stmt->fetchAll();
        if (count($services) !== count($ids)) out(array('ok'=>false,'message'=>'Um dos servicos escolhidos nao esta mais disponivel.'), 422);
        $duration = 0;
        foreach ($services as $s) $duration += (int)$s['duracao_minutos'];
        $end = clone $start; $end->modify('+' . max(30, $duration) . ' minutes');
        $dow = (int)$start->format('w') + 1;
        $hours = $pdo->prepare('SELECT hora_abertura,hora_fechamento,fechado FROM horarios_funcionamento WHERE dia_semana=? LIMIT 1');
        $hours->execute(array($dow)); $day = $hours->fetch();
        if ($day && ((int)$day['fechado'] === 1 || $start->format('H:i:s') < $day['hora_abertura'] || $end->format('H:i:s') > $day['hora_fechamento'])) {
            out(array('ok'=>false,'message'=>'Esse horario esta fora do funcionamento da POISON.'), 409);
        }
        $overlap = $pdo->prepare("SELECT COUNT(*) FROM agendamentos WHERE status NOT IN ('cancelado','faltou') AND data_hora_inicio < ? AND data_hora_fim > ?");
        $overlap->execute(array($end->format('Y-m-d H:i:s'), $start->format('Y-m-d H:i:s')));
        if ((int)$overlap->fetchColumn() > 0) out(array('ok'=>false,'message'=>'Esse horario ja possui um atendimento. Escolha outro horario.'), 409);
        $pdo->beginTransaction();
        $clientId = get_or_create_client($pdo, $name, $phone, optional_text($data, 'email', 150));
        $vehicleId = get_or_create_vehicle($pdo, $clientId, $plate, $brand, $model);
        $stmt = $pdo->prepare("INSERT INTO agendamentos(id_cliente,id_veiculo,data_hora_inicio,data_hora_fim,status,observacoes) VALUES(?,?,?,?, 'agendado', ?)");
        $stmt->execute(array($clientId, $vehicleId, $start->format('Y-m-d H:i:s'), $end->format('Y-m-d H:i:s'), optional_text($data, 'observacoes', 2000)));
        $bookingId = (int)$pdo->lastInsertId();
        $item = $pdo->prepare('INSERT INTO agendamento_servicos(id_agendamento,id_servico,duracao_minutos,valor_cobrado) VALUES(?,?,?,?)');
        foreach ($services as $s) $item->execute(array($bookingId, $s['id_servico'], $s['duracao_minutos'], $s['valor_base']));
        $pdo->commit();
        out(array('ok'=>true,'message'=>'Solicitacao de agendamento registrada. A equipe confirmara pelo telefone.','id_agendamento'=>$bookingId));
    }
    if ($route === 'quote' && $method === 'POST') {
        $data = input_json();
        $name = required_text($data, 'nome', 'seu nome', 120);
        $phone = required_text($data, 'telefone', 'seu telefone', 20);
        $description = required_text($data, 'descricao', 'o que voce precisa', 4000);
        $vehicle = trim(implode(' ', array_filter(array(
            optional_text($data, 'marca', 60), optional_text($data, 'modelo', 80), optional_text($data, 'placa', 8)
        ))));
        if ($vehicle !== '') $description .= "\nVeiculo: " . $vehicle;
        $stmt = $pdo->prepare("INSERT INTO orcamentos(nome_solicitante,telefone,email,descricao_necessidade,status) VALUES(?,?,?,?,'novo')");
        $stmt->execute(array($name, $phone, optional_text($data, 'email', 150), $description));
        $quoteId = (int)$pdo->lastInsertId();
        $ids = isset($data['servicos']) && is_array($data['servicos']) ? array_values(array_unique(array_map('intval', $data['servicos']))) : array();
        if ($ids) {
            $marks = implode(',', array_fill(0, count($ids), '?'));
            $st = $pdo->prepare("SELECT id_servico,valor_base FROM servicos WHERE status='ativo' AND id_servico IN ($marks)");
            $st->execute($ids);
            $item = $pdo->prepare('INSERT IGNORE INTO orcamento_servicos(id_orcamento,id_servico,quantidade,valor_unitario) VALUES(?,?,1,?)');
            foreach ($st->fetchAll() as $s) $item->execute(array($quoteId, $s['id_servico'], $s['valor_base']));
        }
        out(array('ok'=>true,'message'=>'Pedido de orcamento enviado. A POISON entrara em contato.','id_orcamento'=>$quoteId));
    }
    if ($route === 'order' && $method === 'POST') {
        $data = input_json();
        $name = required_text($data, 'nome', 'seu nome', 120);
        $phone = required_text($data, 'telefone', 'seu telefone', 20);
        $productId = isset($data['id_produto']) ? (int)$data['id_produto'] : 0;
        $qty = isset($data['quantidade']) ? (int)$data['quantidade'] : 1;
        if ($productId < 1 || $qty < 1 || $qty > 20) out(array('ok'=>false,'message'=>'Produto ou quantidade invalida.'), 422);
        $pdo->beginTransaction();
        $st = $pdo->prepare("SELECT id_produto,nome,preco,estoque FROM produtos WHERE id_produto=? AND status='ativo' FOR UPDATE");
        $st->execute(array($productId)); $product = $st->fetch();
        if (!$product || (int)$product['estoque'] < $qty) { $pdo->rollBack(); out(array('ok'=>false,'message'=>'Produto sem estoque suficiente.'), 409); }
        $total = (float)$product['preco'] * $qty;
        $st = $pdo->prepare("INSERT INTO pedidos(nome_comprador,telefone,observacoes,status,valor_total) VALUES(?,?,?,'novo',?)");
        $st->execute(array($name, $phone, optional_text($data, 'personalizacao', 255), $total));
        $orderId = (int)$pdo->lastInsertId();
        $pdo->prepare('INSERT INTO pedido_itens(id_pedido,id_produto,quantidade,preco_unitario,personalizacao) VALUES(?,?,?,?,?)')
            ->execute(array($orderId, $productId, $qty, $product['preco'], optional_text($data, 'personalizacao', 255)));
        $pdo->prepare('UPDATE produtos SET estoque=estoque-? WHERE id_produto=?')->execute(array($qty, $productId));
        $pdo->commit();
        out(array('ok'=>true,'message'=>'Pedido registrado. A equipe confirmara disponibilidade e pagamento pelo WhatsApp.','id_pedido'=>$orderId,'valor_total'=>$total));
    }
    if ($route === 'admin_login' && $method === 'POST') {
        $data = input_json();
        $user = required_text($data, 'usuario', 'usuario', 60);
        $pass = required_text($data, 'senha', 'senha', 200);
        $stmt = $pdo->prepare('SELECT id_administrador,nome,usuario,senha_hash,nivel_acesso FROM administradores WHERE usuario=? AND ativo=1 LIMIT 1');
        $stmt->execute(array($user)); $admin = $stmt->fetch();
        if (!$admin || !verify_admin_password($pass, $admin['senha_hash'])) out(array('ok'=>false,'message'=>'Usuario ou senha incorretos.'), 401);
        $random = bin2hex(secure_random_bytes(32));
        $expiry = new DateTime('+' . (int)$config['token_hours'] . ' hours');
        $pdo->prepare('INSERT INTO api_tokens(id_administrador,token_hash,expira_em) VALUES(?,?,?)')
            ->execute(array($admin['id_administrador'], hash('sha256', $random), $expiry->format('Y-m-d H:i:s')));
        $pdo->prepare('UPDATE administradores SET ultimo_acesso=NOW() WHERE id_administrador=?')->execute(array($admin['id_administrador']));
        out(array('ok'=>true,'token'=>$random,'nome'=>$admin['nome'],'nivel_acesso'=>$admin['nivel_acesso']));
    }
    if ($route === 'history' && $method === 'POST') {
        $data = input_json();
        $plate = strtoupper(preg_replace('/[^A-Z0-9]/', '', required_text($data, 'placa', 'a placa', 8)));
        $phone = required_text($data, 'telefone', 'o telefone cadastrado', 20);
        $stmt = $pdo->prepare("SELECT h.id_agendamento,h.data_hora_inicio,h.status,h.servicos,h.total_servicos,h.profissional,c.nome AS cliente
            FROM vw_historico_veiculos h JOIN clientes c ON c.id_cliente=h.id_cliente
            WHERE h.placa=? AND c.telefone=? ORDER BY h.data_hora_inicio DESC LIMIT 30");
        $stmt->execute(array($plate, $phone));
        out(array('ok'=>true,'data'=>$stmt->fetchAll()));
    }
    if ($route === 'contact' && $method === 'POST') {
        $data = input_json();
        $name = required_text($data, 'nome', 'seu nome', 120);
        $message = required_text($data, 'mensagem', 'a mensagem', 4000);
        $stmt = $pdo->prepare("INSERT INTO mensagens_contato(nome,telefone,email,assunto,mensagem,status) VALUES(?,?,?,?,?,'nova')");
        $stmt->execute(array($name, optional_text($data, 'telefone', 20), optional_text($data, 'email', 150), optional_text($data, 'assunto', 150), $message));
        out(array('ok'=>true,'message'=>'Mensagem enviada para a equipe POISON.'));
    }
    if ($route === 'admin_logout' && $method === 'POST') {
        require_admin();
        $pdo->prepare('DELETE FROM api_tokens WHERE token_hash=?')->execute(array(hash('sha256', bearer_token())));
        out(array('ok'=>true,'message'=>'Sessao encerrada.'));
    }
    if ($route === 'admin_services' && $method === 'GET') {
        require_admin();
        $rows = $pdo->query("SELECT s.id_servico,s.nome,s.descricao,s.duracao_minutos,s.valor_base,s.status,s.id_categoria,c.nome AS categoria
            FROM servicos s JOIN categorias_servicos c ON c.id_categoria=s.id_categoria ORDER BY c.nome,s.nome")->fetchAll();
        out(array('ok'=>true,'data'=>$rows));
    }
    if ($route === 'admin_service_create' && $method === 'POST') {
        require_admin('administrador');
        $data = input_json();
        $category = isset($data['id_categoria']) ? (int)$data['id_categoria'] : 0;
        $name = required_text($data, 'nome', 'o nome do servico', 120);
        $duration = isset($data['duracao_minutos']) ? (int)$data['duracao_minutos'] : 0;
        $price = isset($data['valor_base']) ? (float)$data['valor_base'] : -1;
        if ($category < 1 || $duration < 1 || $duration > 1440 || $price < 0) out(array('ok'=>false,'message'=>'Categoria, duracao e preco precisam ser validos.'), 422);
        // exibir_site nao existe no banco original; omitir a coluna mantém compatibilidade.
        $stmt = $pdo->prepare("INSERT INTO servicos(id_categoria,nome,descricao,duracao_minutos,valor_base,status) VALUES(?,?,?,?,?,'ativo')");
        $stmt->execute(array($category, $name, optional_text($data, 'descricao', 4000), $duration, $price));
        out(array('ok'=>true,'message'=>'Servico cadastrado e publicado no catalogo.','id_servico'=>(int)$pdo->lastInsertId()));
    }
    if ($route === 'admin_service_toggle' && $method === 'POST') {
        require_admin('administrador');
        $data = input_json(); $id = isset($data['id_servico']) ? (int)$data['id_servico'] : 0;
        if ($id < 1) out(array('ok'=>false,'message'=>'Servico invalido.'), 422);
        $stmt = $pdo->prepare("UPDATE servicos SET status=IF(status='ativo','inativo','ativo') WHERE id_servico=?");
        $stmt->execute(array($id));
        out(array('ok'=>true,'message'=>'Status do servico atualizado.'));
    }
    if ($route === 'admin_requests' && $method === 'GET') {
        require_admin();
        $appointments = $pdo->query("SELECT a.id_agendamento,c.nome AS cliente,c.telefone,v.placa,v.modelo,a.data_hora_inicio,a.status
            FROM agendamentos a JOIN clientes c ON c.id_cliente=a.id_cliente JOIN veiculos v ON v.id_veiculo=a.id_veiculo
            ORDER BY a.data_hora_inicio DESC LIMIT 50")->fetchAll();
        $quotes = $pdo->query("SELECT id_orcamento,nome_solicitante,telefone,descricao_necessidade,status,criado_em FROM orcamentos ORDER BY criado_em DESC LIMIT 50")->fetchAll();
        out(array('ok'=>true,'agendamentos'=>$appointments,'orcamentos'=>$quotes));
    }
    out(array('ok'=>false,'message'=>'Rota nao encontrada.'), 404);
} catch (PDOException $e) {
    error_log('POISON API PDO: ' . $e->getMessage());
    out(array('ok'=>false,'message'=>'Erro ao acessar o banco de dados. Confira a instalacao da API e o SQL.'), 500);
} catch (Exception $e) {
    error_log('POISON API: ' . $e->getMessage());
    out(array('ok'=>false,'message'=>'Nao foi possivel concluir a solicitacao.'), 500);
}
