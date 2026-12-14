<?php
require_once __DIR__ . '/inc/functions.php';
$pageTitle = 'Historico por veiculo';
$plate = strtoupper(preg_replace('/[^A-Z0-9]/', '', (isset($_GET['placa']) ? $_GET['placa'] : '')));
$phone = preg_replace('/\D/', '', (isset($_GET['telefone']) ? $_GET['telefone'] : ''));
$rows = []; $searched = false; $error = '';
if ($plate !== '' && $phone !== '') {
    $searched = true;
    try {
        $sql = "SELECT hv.* FROM vw_historico_veiculos hv
                INNER JOIN clientes c ON c.id_cliente=hv.id_cliente
                WHERE hv.placa=?
                AND REPLACE(REPLACE(REPLACE(REPLACE(c.telefone,'(',''),')',''),'-',''),' ','')=?
                ORDER BY hv.data_hora_inicio DESC";
        $st = db()->prepare($sql); $st->bind_param('ss', $plate, $phone); $st->execute();
        $rows = fetch_all($st);
    } catch (Exception $e) { $error = 'Nao foi possivel consultar o historico. Confira se as views do banco foram criadas.'; }
}
require __DIR__ . '/inc/header.php';
?>
<section class="page-hero"><div class="container"><div class="eyebrow">MEMORIA DE CUIDADO</div><h1>HISTORICO DO<br><span class="text-red">SEU VEICULO.</span></h1><p>Informe a placa e o telefone cadastrado do proprietario para consultar os atendimentos. Essa verificacao ajuda a proteger os dados do cliente.</p></div></section>
<section class="section"><div class="container">
<form class="search-row" method="get"><input name="placa" maxlength="8" required placeholder="Placa do veiculo" value="<?=h((isset($_GET['placa']) ? $_GET['placa'] : ''))?>"><input name="telefone" required placeholder="Telefone cadastrado" value="<?=h((isset($_GET['telefone']) ? $_GET['telefone'] : ''))?>"><button class="btn btn-red">CONSULTAR ↗</button></form>
<?php if($error): ?><div class="empty-state" style="margin-top:28px"><?=h($error)?></div>
<?php elseif($searched && !$rows): ?><div class="empty-state" style="margin-top:28px">Nenhum atendimento localizado com essa combinacao de placa e telefone. Confira os dados ou entre em contato com a equipe.</div>
<?php elseif($rows): ?><div style="margin-top:35px"><div class="section-head"><div><div class="eyebrow">VEICULO LOCALIZADO</div><h2><?=h($rows[0]['marca'].' '.$rows[0]['modelo'])?></h2><p>Placa: <strong><?=h($rows[0]['placa'])?></strong> • Cor: <?=h($rows[0]['cor'])?></p></div><span class="badge red"><?=count($rows)?> registro(s)</span></div><div class="table-wrap"><table class="data-table"><thead><tr><th>Data</th><th>Atendimento</th><th>Servicos</th><th>Profissional</th><th>Total dos servicos</th><th>Status</th></tr></thead><tbody><?php foreach($rows as $r): ?><tr><td><?=date('d/m/Y H:i',strtotime($r['data_hora_inicio']))?></td><td>#<?=$r['id_agendamento']?></td><td><?=h($r['servicos']?:$r['combo']?:'Nao informado')?></td><td><?=h($r['profissional']?:'A definir')?></td><td><?=brl($r['total_servicos'])?></td><td><span class="badge <?=in_array($r['status'],['concluido','confirmado'])?'red':''?>"><?=h(str_replace('_',' ',$r['status']))?></span></td></tr><?php endforeach; ?></tbody></table></div><p class="note">Os dados exibidos refletem os registros disponiveis no sistema. Valores de pagamentos podem ser consultados pela equipe administrativa.</p></div><?php endif; ?>
</div></section>
<?php require __DIR__ . '/inc/footer.php'; ?>
