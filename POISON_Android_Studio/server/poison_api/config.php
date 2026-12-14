<?php
// Copie/ajuste estas configuracoes para o seu servidor local.
// USBWebServer original: host=127.0.0.1, porta=3307, usuario=root, senha=usbw.
// XAMPP padrao: host=127.0.0.1, porta=3306, usuario=root, senha vazia.

return array(
    'db_host' => '127.0.0.1',
    'db_port' => '3307',
    'db_name' => 'poison_estetica',
    'db_user' => 'root',
    'db_pass' => 'usbw',
    'cors_origin' => '*', // Em producao, restrinja ao necessario.
    'token_hours' => 8
);
