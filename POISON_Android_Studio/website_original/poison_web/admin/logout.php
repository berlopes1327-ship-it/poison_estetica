<?php require_once __DIR__.'/../inc/functions.php';$_SESSION=[];session_regenerate_id(true);flash('Sessao encerrada com sucesso.');redirect('admin/login.php');
