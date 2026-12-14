# POISON — Aplicativo Android + MySQL

Projeto Android Studio em Kotlin + Jetpack Compose, com identidade visual preta e vermelha, conectado ao banco MySQL por uma API REST em PHP.

## O que o aplicativo contém

- Tela inicial POISON com atalhos e WhatsApp.
- Catálogo de serviços carregado diretamente do MySQL (lavagem, higienização, polimento, vitrificação, insulfilm, PPF e demais serviços cadastrados).
- Exibição de combos e promoções ativos.
- Solicitação de agendamento com dados do cliente, veículo, serviços, data e horário.
- Solicitação de orçamento com serviços e descrição do que o cliente precisa.
- Loja de produtos/cheirinhos com registro de pedidos e baixa do estoque.
- Consulta de histórico por placa e telefone cadastrado.
- Login do painel administrativo; administradores autorizados podem cadastrar/ativar/inativar serviços sem alterar o código do aplicativo.
- Operadores podem entrar, mas apenas o perfil `administrador` pode cadastrar ou ativar/inativar serviços pela API.

O WhatsApp usado é **27 99929-1037**.

## Arquitetura (importante)

O Android **não se conecta diretamente ao MySQL**. O app chama a API PHP, e a API acessa o MySQL no servidor. Assim, a senha do banco não fica gravada no APK.

```text
Aplicativo Android (Kotlin)
          |
          | HTTP / JSON
          v
API PHP em /poison_api/index.php
          |
          | PDO MySQL
          v
Banco MySQL: poison_estetica
```

## 1. Criar/importar o banco de dados

No phpMyAdmin, importe este arquivo:

`sql/poison_android_database.sql`

Ele contém o banco POISON completo e a tabela `api_tokens` que permite autenticação segura do painel no Android. O SQL usa `CREATE TABLE IF NOT EXISTS` e não apaga tabelas existentes. Se você já importou o banco e não quer executar o script completo novamente, importe apenas `sql/api_install.sql`.

### Se o aplicativo abrir, mas nao mostrar servicos ou produtos

Esta versao tambem aceita o `database.sql` original do site. A versao antiga desse banco nao tinha todas as colunas que a primeira API do Android tentava consultar, e tambem nao possuia a tabela da loja. Para corrigir sem apagar seus dados:

1. No phpMyAdmin, selecione `poison_estetica`.
2. Clique em **Importar** e importe `sql/catalogo_android_migration.sql`.
3. Copie a pasta `server/poison_api` desta versao atualizada para a pasta publica do Apache, substituindo os arquivos da API antiga.
4. Confira os dados de MySQL em `poison_api/config.php`.
5. Com Apache e MySQL ligados, abra no navegador do computador: `http://localhost:8080/poison_api/index.php?route=catalog_status`.
6. O retorno deve mostrar `"ok": true`, uma quantidade de servicos ativos e pelo menos 1 produto com estoque. Depois, no aplicativo, entre em **Servicos** ou **Loja** e toque no botao de atualizar.

Se voce usa outra porta HTTP, ajuste `API_BASE_URL` em `AppConfig.kt` e o endereco no teste do navegador. Em emulador Android use `10.0.2.2`; no navegador do computador use `localhost`.

## 2. Instalar a API PHP no servidor local

Copie a pasta:

`server/poison_api`

para a pasta pública do Apache. Exemplos:

- USBWebServer: `USBWebserver v8.6/root/poison_api`
- XAMPP: `C:/xampp/htdocs/poison_api`

Edite `poison_api/config.php` com os dados do MySQL.

### USBWebServer (configuração comum)

```php
'db_host' => '127.0.0.1',
'db_port' => '3307',
'db_name' => 'poison_estetica',
'db_user' => 'root',
'db_pass' => 'usbw',
```

### XAMPP padrão

```php
'db_host' => '127.0.0.1',
'db_port' => '3306',
'db_name' => 'poison_estetica',
'db_user' => 'root',
'db_pass' => '',
```

Requisitos do servidor: PHP 5.4.17 ou superior, extensão PDO MySQL e OpenSSL habilitadas, MySQL 5.6+ ou MariaDB. Em versões recentes, o projeto usa `password_hash()`; em PHP antigo usa bcrypt por `crypt()` com salt aleatório do OpenSSL. Para segurança e manutenção, prefira atualizar o PHP sempre que possível.

### Testar a API

Com Apache e MySQL ligados, abra no navegador do computador:

`http://localhost:8080/poison_api/index.php?route=services`

Se usar XAMPP na porta 80:

`http://localhost/poison_api/index.php?route=services`

A resposta deve ser JSON com `"ok": true` e a lista de serviços. Se aparecer erro de banco, revise `config.php` e a importação SQL.

## 3. Criar o primeiro administrador

Não existe senha administrativa padrão dentro do banco. Crie a primeira conta pelo utilitário PHP:

1. Abra o Prompt de Comando/terminal.
2. Entre na pasta `poison_api`.
3. Execute `php create_admin.php`.
4. Informe nome, usuário, e-mail e uma senha forte de pelo menos 10 caracteres.

O script só funciona pelo terminal (não pela internet) e grava a senha usando `password_hash()`. Depois, entre no aplicativo em **Área Administrativa**. Apenas contas ativas da tabela `administradores` podem entrar.

## 4. Abrir no Android Studio

1. Extraia o ZIP do projeto.
2. No Android Studio, escolha **Open**.
3. Selecione a pasta principal `POISON_Android` (a pasta que contém `settings.gradle.kts`).
4. Aguarde a sincronização do Gradle e a instalação das dependências.
5. Inicie um emulador Android e clique em **Run**.

Na primeira sincronização, o Android Studio precisa baixar as dependências Gradle/AndroidX pela internet.

### Endereço da API no emulador

O arquivo `app/src/main/java/br/com/poison/estetica/AppConfig.kt` já está configurado para USBWebServer na porta HTTP 8080:

```kotlin
const val API_BASE_URL = "http://10.0.2.2:8080/poison_api/index.php"
```

`10.0.2.2` é o endereço especial usado pelo emulador Android para acessar o próprio computador. Se o Apache estiver em outra porta, ajuste a URL. Para XAMPP na porta 80, use:

```kotlin
const val API_BASE_URL = "http://10.0.2.2/poison_api/index.php"
```

### Usar em um celular Android físico

O celular e o computador precisam estar na mesma rede Wi-Fi. No `AppConfig.kt`, troque `10.0.2.2` pelo IP local do computador, por exemplo:

```kotlin
const val API_BASE_URL = "http://192.168.0.15:8080/poison_api/index.php"
```

Use o IP real do seu computador, não copie o exemplo sem conferir. O Firewall do Windows precisa permitir acesso ao Apache.

## 5. Gerar APK

No Android Studio, depois que o projeto sincronizar:

- Para testar: **Run > Run 'app'**.
- Para gerar APK de teste: **Build > Build Bundle(s) / APK(s) > Build APK(s)**.

O APK de debug normalmente fica em `app/build/outputs/apk/debug/app-debug.apk`.

## Observações e limites desta versão

- O agendamento é uma solicitação; a equipe POISON ainda precisa confirmar o horário e o valor final.
- Preços cadastrados no banco são valores de referência e devem ser revisados pela empresa.
- Os pedidos da loja ficam registrados e reservam o estoque; pagamento/entrega são confirmados pela equipe.
- A tela administrativa no app gerencia o catálogo de serviços e mostra a quantidade de solicitações. O gerenciamento detalhado de clientes, financeiro, produtos e status de pedidos continua disponível para ser integrado/expandido no painel web.
- O projeto foi preparado como código-fonte Android Studio. Este ambiente não possui Android SDK/Gradle instalados, portanto não foi possível compilar o APK aqui. O código PHP foi verificado com `php -l`; a primeira compilação deve ser feita no Android Studio.
- Para publicar na internet, use HTTPS, restrinja CORS, configure credenciais fortes, faça backup e desative tráfego HTTP simples. A configuração atual de HTTP claro é para desenvolvimento local.
