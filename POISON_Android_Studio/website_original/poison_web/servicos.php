<?php
require_once __DIR__ . '/inc/functions.php';
$pageTitle='Servicos';
$services=[];
try{$sql="SELECT s.id_servico,s.nome,s.descricao,s.duracao_minutos,s.valor_base,c.nome AS categoria FROM servicos s INNER JOIN categorias_servicos c ON c.id_categoria=s.id_categoria WHERE s.status='ativo' ORDER BY c.nome,s.nome";$services=db_rows(db()->query($sql));}catch(Exception $e){$error='Nao foi possivel carregar os servicos. Importe o banco e confira a conexao.';}
require __DIR__ . '/inc/header.php';
?>
<section class="page-hero"><div class="container"><div class="eyebrow">NOSSO PORTFOLIO</div><h1>SERVICOS QUE<br><span class="text-red">ELEVAM O PADRAO.</span></h1><p>Procedimentos de estetica automotiva para cuidar, renovar e proteger seu veiculo. Os valores exibidos sao referencias e podem variar conforme avaliacao.</p></div></section>
<section class="section"><div class="container">
<?php if(!empty($error)): ?><div class="empty-state"><?= h($error) ?></div><?php elseif(!$services): ?><div class="empty-state">Nenhum servico ativo foi cadastrado ainda.</div><?php else: ?>
<div class="cards"><?php foreach($services as $i=>$s): ?><article class="card"><span class="card-number"><?= str_pad((string)($i+1),2,'0',STR_PAD_LEFT) ?></span><div class="eyebrow"><?= h($s['categoria']) ?></div><h3 style="margin-top:18px"><?= h($s['nome']) ?></h3><p><?= h($s['descricao']) ?></p><div class="price"><?= brl($s['valor_base']) ?> <small>/ referencia</small></div><p class="muted">Duracao estimada: <?= (int)$s['duracao_minutos'] ?> min</p><a class="btn btn-red" href="<?= h(url('agendar.php?servico='.(int)$s['id_servico'])) ?>">SOLICITAR ESTE SERVICO ↗</a></article><?php endforeach; ?></div>
<?php endif; ?>
</div></section><section class="cta-band"><div><h2>NA DUVIDA, FALE COM A GENTE.</h2><p>O atendimento pode orientar a escolha do procedimento ideal.</p></div><a class="btn" href="<?= h(url('atendimento.php')) ?>">FALAR COM A POISON ↗</a></section>
<?php require __DIR__ . '/inc/footer.php'; ?>
