<?php
require_once __DIR__ . '/functions.php';
$pageTitle = (isset($pageTitle) ? $pageTitle : 'POISON Estetica Automotiva');
$currentPage = basename((isset($_SERVER['PHP_SELF']) ? $_SERVER['PHP_SELF'] : 'index.php'));
$flashMessage = take_flash();
?>
<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="theme-color" content="#080808">
  <meta name="description" content="POISON Estetica Automotiva. Cuidado, protecao e detalhamento para seu veiculo.">
  <title><?= h($pageTitle) ?> | POISON</title>
  <link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@500;600;700;800;900&family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="<?= h(url('assets/css/style.css')) ?>">
  <script defer src="<?= h(url('assets/js/app.js')) ?>"></script>
</head>
<body>
<div class="announcement"><span class="red-dot"></span> ESTETICA AUTOMOTIVA • CUIDADO EM CADA DETALHE <span class="announcement-right">POISON DETAIL STUDIO</span></div>
<header class="site-header">
  <a class="brand" href="<?= h(url('index.php')) ?>"><img src="<?= h(url('assets/images/logo-poison.jpg')) ?>" alt="Logo POISON Estetica Automotiva"><span><b>POISON</b><small>ESTETICA AUTOMOTIVA</small></span></a>
  <button class="menu-toggle" aria-label="Abrir menu" aria-expanded="false">☰</button>
  <nav class="main-nav">
    <a class="<?= $currentPage==='index.php'?'active':'' ?>" href="<?= h(url('index.php')) ?>">Inicio</a>
    <a class="<?= $currentPage==='servicos.php'?'active':'' ?>" href="<?= h(url('servicos.php')) ?>">Servicos</a>
    <a class="<?= $currentPage==='combos.php'?'active':'' ?>" href="<?= h(url('combos.php')) ?>">Combos</a>
    <a class="<?= $currentPage==='promocoes.php'?'active':'' ?>" href="<?= h(url('promocoes.php')) ?>">Promocoes</a>
    <a class="<?= $currentPage==='historico.php'?'active':'' ?>" href="<?= h(url('historico.php')) ?>">Historico</a>
    <a class="<?= $currentPage==='atendimento.php'?'active':'' ?>" href="<?= h(url('atendimento.php')) ?>">Atendimento</a>
  </nav>
  <a class="btn btn-red header-cta" href="<?= h(url('agendar.php')) ?>">AGENDAR <span>↗</span></a>
</header>
<?php if ($flashMessage): ?><div class="flash flash-<?= h($flashMessage['type']) ?>"><?= h($flashMessage['message']) ?></div><?php endif; ?>
<main>
