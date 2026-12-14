POISON ESTETICA AUTOMOTIVA - SISTEMA WEB
========================================

VERSAO COMPATIVEL COM USBWEBSERVER 8.6 (PHP 5.4.17)
----------------------------------------------------
Esta edicao foi ajustada para a versao antiga de PHP da instalacao
tradicional do USBWebserver 8.6. Evita recursos de PHP 7/8, como
strict_types, tipos de retorno, operador ??, Throwable, random_bytes,
password_verify e mysqli_stmt::get_result.

Tecnologias
- PHP 5.4.17 ou superior
- MySQL 5.6 ou superior
- HTML5, CSS3 e JavaScript puro
- PHP com MySQLi (nao usa PDO e nao usa JSON)

1. INSTALACAO NO USBWEBSERVER
-----------------------------
1) Extraia a pasta poison_web para USBWebserver v8.6\root\
2) Inicie Apache e MySQL no USBWebserver.
3) Abra o phpMyAdmin pelo menu do USBWebserver.
4) Importe database.sql pela aba Importar.
5) Acesse http://localhost/poison_web/ (ajuste a URL se mudou o nome).

Mantenha a pasta interna poison_web diretamente dentro de root.
O caminho deve ficar parecido com USBWebserver v8.6\root\poison_web\index.php.

2. INSTALACAO NO XAMPP
----------------------
1) Extraia poison_web dentro de C:\xampp\htdocs\
2) Inicie Apache e MySQL.
3) Acesse http://localhost/phpmyadmin e importe database.sql.
4) Acesse http://localhost/poison_web/.

3. CONEXAO COM O MYSQL
----------------------
Edite inc/config.php se suas credenciais forem diferentes:
DB_HOST = localhost
DB_USER = root
Para USBWebserver v8.6 original, os valores iniciais sao:
DB_PASS = 'usbw'
DB_NAME = poison_estetica
DB_PORT = 3307

Confira a porta em Settings > Port MySQL. Algumas versoes atualizadas usam
3306. Para XAMPP, normalmente ajuste DB_PASS para '' e DB_PORT para 3306.

4. ACESSO ADMINISTRATIVO LOCAL
------------------------------
Endereco: http://localhost/poison_web/admin/login.php
Usuario: admin
Senha: Poison@2026

As credenciais sao demonstrativas. Troque-as antes de publicar na internet.
A senha de exemplo e verificada por SHA-256 para manter compatibilidade com
PHP 5.4. Em servidores modernos, prefira password_hash().

5. PAGINAS E RECURSOS
---------------------
- Inicio: logo POISON e foto enviada do Honda Civic.
- Servicos, combos e promocoes: catalogo ligado ao banco.
- Agendamento: registra cliente, veiculo, servicos e solicitacao.
- Historico: consulta pela placa e telefone cadastrado.
- Atendimento: assistente virtual com respostas predefinidas.
- Painel administrativo: agenda, clientes, veiculos, servicos e financeiro.

OBSERVACOES
-----------
- O agendamento e uma solicitacao; a equipe deve confirmar horario e valores.
- O atendimento virtual desta versao nao usa IA externa.
- O historico exige placa e telefone para reduzir exposicao de dados.
- Antes de publicar na internet, configure HTTPS, senha forte, privacidade,
  backups e credenciais administrativas exclusivas.
