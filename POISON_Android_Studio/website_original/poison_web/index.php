<?php
require_once __DIR__ . '/inc/functions.php';
$pageTitle = 'Inicio';
$services = [];
try { $services = db_rows(db()->query("SELECT id_servico,nome,descricao,valor_base,duracao_minutos FROM servicos WHERE status='ativo' ORDER BY id_servico LIMIT 3")); } catch (Exception $e) {}
require __DIR__ . '/inc/header.php';
?>
<section class="hero">
 <div class="hero-copy">
  <div class="eyebrow">ESTETICA AUTOMOTIVA • DETAIL STUDIO</div>
  <h1>SEU CARRO.<br><span>NOSSO</span> <em>PADRAO.</em></h1>
  <p class="lead">Muito mais que limpeza. Um cuidado minucioso com cada superficie, acabamento e detalhe para valorizar o que voce tem de melhor na garagem.</p>
  <div class="hero-actions"><a class="btn btn-red" href="<?= h(url('agendar.php')) ?>">AGENDAR MEU HORARIO <span>↗</span></a><a class="btn btn-outline" href="<?= h(url('servicos.php')) ?>">EXPLORAR SERVICOS</a></div>
  <div class="hero-meta"><div><strong>PRECISAO</strong><span>CADA DETALHE IMPORTA</span></div><div><strong>PROTECAO</strong><span>ACABAMENTO PREMIUM</span></div><div><strong>POISON</strong><span>IDENTIDADE FORTE</span></div></div>
 </div>
 <div class="hero-car"><img src="<?= h(url('assets/images/civic.jpg')) ?>" alt="Honda Civic preto usado na campanha da POISON"><div class="hero-tag">HONDA CIVIC <span>• POISON EDITION</span></div></div>
</section>
<div class="trust-strip"><div class="trust-item"><span class="trust-icon">✦</span><div><strong>Detalhamento</strong><small>Atencao em cada canto</small></div></div><div class="trust-item"><span class="trust-icon">◈</span><div><strong>Protecao</strong><small>Mais brilho e cuidado</small></div></div><div class="trust-item"><span class="trust-icon">⌁</span><div><strong>Agendamento</strong><small>Organize sua visita</small></div></div><div class="trust-item"><span class="trust-icon">◎</span><div><strong>Historico</strong><small>Registro por veiculo</small></div></div></div>
<section class="section"><div class="container"><div class="section-head"><div><div class="eyebrow">O QUE FAZEMOS</div><h2>CUIDADO QUE<br>APARECE.</h2></div><p>Servicos pensados para renovar, corrigir e proteger. Escolha o cuidado ideal para seu carro e solicite uma avaliacao.</p></div>
<div class="cards">
<?php $icons=['✧','◉','◇']; foreach(($services ?: [['nome'=>'Lavagem tecnica detalhada','descricao'=>'Limpeza cuidadosa da parte externa, rodas e acabamentos.','valor_base'=>120],['nome'=>'Higienizacao interna completa','descricao'=>'Limpeza profunda de bancos, carpetes, teto e paineis.','valor_base'=>350],['nome'=>'Polimento tecnico','descricao'=>'Correcao de pintura e realce de brilho.','valor_base'=>650]]) as $i=>$s): ?>
 <article class="card"><span class="card-number">0<?= $i+1 ?></span><div class="card-icon"><?= $icons[$i%3] ?></div><h3><?= h($s['nome']) ?></h3><p><?= h($s['descricao']) ?></p><div class="price"><?= brl($s['valor_base']) ?> <small>/ a partir de</small></div><a class="card-link" href="<?= h(url('servicos.php')) ?>">VER DETALHES <span>↗</span></a></article>
<?php endforeach; ?>
</div></div></section>
<section class="section" style="background:#0d0e10"><div class="container split-feature"><div class="split-image"><img src="<?= h(url('assets/images/civic.jpg')) ?>" alt="Civic preto personalizado da campanha POISON"></div><div><div class="eyebrow">A ATITUDE POISON</div><h2>NAO E SO<br>ESTAR LIMPO.<br><span class="text-red">E SE DESTACAR.</span></h2><p class="lead">A estetica automotiva certa valoriza o visual, preserva materiais e transforma a experiencia de cuidar do seu veiculo.</p><ul class="check-list"><li>Processos cuidadosos para cada tipo de superficie</li><li>Servicos e combos para diferentes necessidades</li><li>Historico de atendimento vinculado a placa</li><li>Agendamento organizado e acompanhamento</li></ul><a class="btn btn-red" href="<?= h(url('agendar.php')) ?>">QUERO CUIDAR DO MEU CARRO ↗</a></div></div></section>
<section class="section"><div class="container"><div class="section-head"><div><div class="eyebrow">SUA EXPERIENCIA</div><h2>DA PRIMEIRA<br>MENSAGEM AO BRILHO FINAL.</h2></div></div><div class="cards"><article class="card"><div class="card-icon">01</div><h3>Escolha o servico</h3><p>Consulte os procedimentos, valores de referencia e combos disponiveis.</p><a class="card-link" href="<?= h(url('servicos.php')) ?>">CONSULTAR <span>↗</span></a></article><article class="card"><div class="card-icon">02</div><h3>Agende seu horario</h3><p>Informe seus dados, a placa e os servicos desejados para registrar sua solicitacao.</p><a class="card-link" href="<?= h(url('agendar.php')) ?>">AGENDAR <span>↗</span></a></article><article class="card"><div class="card-icon">03</div><h3>Acompanhe o historico</h3><p>Consulte os atendimentos associados ao seu veiculo usando a placa.</p><a class="card-link" href="<?= h(url('historico.php')) ?>">CONSULTAR PLACA <span>↗</span></a></article></div></div></section>
<section class="cta-band"><div><h2>SEU CARRO MERECE POISON.</h2><p>Reserve seu atendimento e venha elevar o padrao de cuidado.</p></div><a class="btn" href="<?= h(url('agendar.php')) ?>">SOLICITAR AGENDAMENTO ↗</a></section>
<?php require __DIR__ . '/inc/footer.php'; ?>
