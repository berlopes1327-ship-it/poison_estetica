-- POISON - MIGRACAO DO CATALOGO PARA O APLICATIVO ANDROID
-- Execute no phpMyAdmin, com o banco poison_estetica selecionado.
-- Compatibilidade com o database.sql original do site e com o banco completo.
-- Nao apaga dados existentes. Insere somente categorias/servicos/produtos ausentes.

CREATE DATABASE IF NOT EXISTS poison_estetica
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE poison_estetica;
SET NAMES utf8mb4;

-- Categorias iniciais do catalogo.
INSERT IGNORE INTO categorias_servicos (nome,descricao) VALUES
('Lavagem e detalhamento','Lavagens de manutencao, lavagem tecnica e detalhamento.'),
('Higienizacao interna','Limpeza profunda de bancos, teto, carpetes e interior.'),
('Polimento e pintura','Polimento, correcao e acabamento da pintura.'),
('Vitrificacao e protecao','Vitrificacao, ceras, selantes e protecao de pintura.'),
('Insulfilm e peliculas','Aplicacao e remocao de peliculas automotivas.'),
('PPF e protecao de pintura','Peliculas transparentes de protecao da pintura.'),
('Rodas e pneus','Limpeza, revitalizacao e protecao de rodas e pneus.'),
('Estetica externa','Revitalizacao de plasticos, farois e acabamentos externos.'),
('Estetica interna','Limpeza e conservacao de couro, plasticos e superficies internas.'),
('Motor e chassis','Limpeza tecnica do motor, caixas de roda e chassis.'),
('Vidros','Limpeza, tratamento e protecao de vidros.');

-- Catalogo inicial. Os precos sao referencias editaveis; o valor final
-- deve ser confirmado pela equipe conforme o veiculo e a avaliacao.
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Lavagem simples','Lavagem externa de manutencao.',60,80.00,'ativo' FROM categorias_servicos c WHERE c.nome='Lavagem e detalhamento' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Lavagem simples');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Lavagem tecnica detalhada','Lavagem detalhada de carroceria, rodas, pneus e caixas de roda.',120,150.00,'ativo' FROM categorias_servicos c WHERE c.nome='Lavagem e detalhamento' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Lavagem tecnica detalhada');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Lavagem premium','Lavagem detalhada com acabamento e protecao de manutencao.',150,220.00,'ativo' FROM categorias_servicos c WHERE c.nome='Lavagem e detalhamento' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Lavagem premium');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Higienizacao de bancos','Limpeza profunda dos bancos conforme o tipo de revestimento.',180,280.00,'ativo' FROM categorias_servicos c WHERE c.nome='Higienizacao interna' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Higienizacao de bancos');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Higienizacao de teto','Limpeza cuidadosa do forro interno do teto.',120,180.00,'ativo' FROM categorias_servicos c WHERE c.nome='Higienizacao interna' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Higienizacao de teto');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Higienizacao de carpetes e tapetes','Limpeza profunda de carpetes e tapetes.',150,220.00,'ativo' FROM categorias_servicos c WHERE c.nome='Higienizacao interna' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Higienizacao de carpetes e tapetes');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Higienizacao interna completa','Limpeza detalhada de bancos, teto, carpetes, paineis e portas.',300,450.00,'ativo' FROM categorias_servicos c WHERE c.nome='Higienizacao interna' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Higienizacao interna completa');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Hidratacao de couro','Limpeza e hidratacao de bancos e superficies de couro.',120,220.00,'ativo' FROM categorias_servicos c WHERE c.nome='Estetica interna' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Hidratacao de couro');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Oxi-sanitizacao interna','Tratamento complementar de higienizacao do interior.',90,180.00,'ativo' FROM categorias_servicos c WHERE c.nome='Estetica interna' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Oxi-sanitizacao interna');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Polimento comercial','Polimento para realce de brilho e reducao de marcas superficiais.',240,450.00,'ativo' FROM categorias_servicos c WHERE c.nome='Polimento e pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Polimento comercial');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Polimento tecnico em 2 etapas','Correcao de pintura em duas etapas, apos avaliacao.',480,850.00,'ativo' FROM categorias_servicos c WHERE c.nome='Polimento e pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Polimento tecnico em 2 etapas');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Polimento tecnico em 3 etapas','Correcao avancada de pintura conforme avaliacao.',600,1200.00,'ativo' FROM categorias_servicos c WHERE c.nome='Polimento e pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Polimento tecnico em 3 etapas');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Polimento de farois','Recuperacao da transparencia dos farois.',120,180.00,'ativo' FROM categorias_servicos c WHERE c.nome='Polimento e pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Polimento de farois');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Vitrificacao de pintura','Aplicacao de protecao ceramica apos preparacao da pintura.',600,1200.00,'ativo' FROM categorias_servicos c WHERE c.nome='Vitrificacao e protecao' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Vitrificacao de pintura');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Vitrificacao de vidros','Aplicacao de protecao hidrofobica nos vidros.',120,250.00,'ativo' FROM categorias_servicos c WHERE c.nome='Vitrificacao e protecao' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Vitrificacao de vidros');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Selante de pintura','Aplicacao de selante para protecao e brilho.',90,180.00,'ativo' FROM categorias_servicos c WHERE c.nome='Vitrificacao e protecao' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Selante de pintura');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Enceramento tecnico','Aplicacao de cera automotiva de protecao.',90,150.00,'ativo' FROM categorias_servicos c WHERE c.nome='Vitrificacao e protecao' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Enceramento tecnico');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Descontaminacao de pintura','Remocao de contaminantes ferrosos e aderidos a superficie.',150,250.00,'ativo' FROM categorias_servicos c WHERE c.nome='Polimento e pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Descontaminacao de pintura');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Aplicacao de insulfilm','Instalacao de pelicula automotiva. Valor final conforme veiculo e pelicula escolhida.',180,450.00,'ativo' FROM categorias_servicos c WHERE c.nome='Insulfilm e peliculas' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Aplicacao de insulfilm');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Remocao de insulfilm','Remocao cuidadosa de pelicula existente.',120,180.00,'ativo' FROM categorias_servicos c WHERE c.nome='Insulfilm e peliculas' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Remocao de insulfilm');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Pelicula para-brisa','Aplicacao de pelicula no para-brisa conforme especificacao e legislacao aplicavel.',90,250.00,'ativo' FROM categorias_servicos c WHERE c.nome='Insulfilm e peliculas' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Pelicula para-brisa');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'PPF em areas de toque','Protecao em macanetas, bordas e areas de contato.',120,500.00,'ativo' FROM categorias_servicos c WHERE c.nome='PPF e protecao de pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='PPF em areas de toque');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'PPF frontal parcial','Aplicacao de PPF em areas frontais selecionadas, sob avaliacao.',480,2500.00,'ativo' FROM categorias_servicos c WHERE c.nome='PPF e protecao de pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='PPF frontal parcial');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'PPF frontal completo','Protecao PPF para o conjunto frontal do veiculo.',720,4500.00,'ativo' FROM categorias_servicos c WHERE c.nome='PPF e protecao de pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='PPF frontal completo');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'PPF veiculo completo','Projeto de protecao integral sob consulta e avaliacao.',1440,12000.00,'ativo' FROM categorias_servicos c WHERE c.nome='PPF e protecao de pintura' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='PPF veiculo completo');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Limpeza detalhada de rodas','Limpeza detalhada de rodas e caixas de roda.',60,120.00,'ativo' FROM categorias_servicos c WHERE c.nome='Rodas e pneus' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Limpeza detalhada de rodas');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Hidratacao de pneus','Acabamento e protecao dos pneus.',30,40.00,'ativo' FROM categorias_servicos c WHERE c.nome='Rodas e pneus' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Hidratacao de pneus');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Revitalizacao de plasticos externos','Tratamento e acabamento de plasticos externos.',90,160.00,'ativo' FROM categorias_servicos c WHERE c.nome='Estetica externa' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Revitalizacao de plasticos externos');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Revitalizacao de farois','Restauracao da transparencia dos farois.',120,180.00,'ativo' FROM categorias_servicos c WHERE c.nome='Estetica externa' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Revitalizacao de farois');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Limpeza tecnica do motor','Limpeza cuidadosa do compartimento do motor.',90,200.00,'ativo' FROM categorias_servicos c WHERE c.nome='Motor e chassis' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Limpeza tecnica do motor');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Limpeza de chassi e caixas de roda','Limpeza tecnica das partes inferiores acessiveis.',150,280.00,'ativo' FROM categorias_servicos c WHERE c.nome='Motor e chassis' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Limpeza de chassi e caixas de roda');
INSERT INTO servicos (id_categoria,nome,descricao,duracao_minutos,valor_base,status)
SELECT c.id_categoria,'Limpeza de vidros','Limpeza detalhada dos vidros internos e externos.',45,60.00,'ativo' FROM categorias_servicos c WHERE c.nome='Vidros' AND NOT EXISTS (SELECT 1 FROM servicos s WHERE s.id_categoria=c.id_categoria AND s.nome='Limpeza de vidros');

-- Loja: tabela de produtos e estrutura para registrar pedidos.
CREATE TABLE IF NOT EXISTS produtos (
  id_produto BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  descricao TEXT DEFAULT NULL,
  categoria VARCHAR(80) NOT NULL DEFAULT 'Acessorios',
  aroma VARCHAR(80) DEFAULT NULL,
  personalizavel TINYINT(1) NOT NULL DEFAULT 0,
  preco DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  estoque INT NOT NULL DEFAULT 0,
  imagem VARCHAR(255) DEFAULT NULL,
  status ENUM('ativo','inativo','esgotado') NOT NULL DEFAULT 'ativo',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_produto),
  KEY idx_produtos_status (status),
  KEY idx_produtos_nome (nome),
  KEY idx_produtos_categoria (categoria)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pedidos (
  id_pedido BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cliente BIGINT UNSIGNED DEFAULT NULL,
  nome_comprador VARCHAR(120) NOT NULL,
  telefone VARCHAR(20) NOT NULL,
  email VARCHAR(150) DEFAULT NULL,
  endereco_entrega TEXT DEFAULT NULL,
  observacoes TEXT DEFAULT NULL,
  status ENUM('novo','aguardando_pagamento','pago','em_preparacao','pronto','enviado','entregue','cancelado') NOT NULL DEFAULT 'novo',
  forma_pagamento ENUM('pix','dinheiro','cartao_credito','cartao_debito','outro') DEFAULT NULL,
  valor_total DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_pedido),
  KEY idx_pedido_status_data (status,criado_em)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS pedido_itens (
  id_item BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_pedido BIGINT UNSIGNED NOT NULL,
  id_produto BIGINT UNSIGNED NOT NULL,
  quantidade SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  preco_unitario DECIMAL(10,2) NOT NULL,
  personalizacao VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id_item),
  KEY idx_item_pedido (id_pedido),
  KEY idx_item_produto (id_produto),
  CONSTRAINT fk_poison_item_pedido FOREIGN KEY (id_pedido)
    REFERENCES pedidos(id_pedido) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_poison_item_produto FOREIGN KEY (id_produto)
    REFERENCES produtos(id_produto) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO produtos (nome,descricao,categoria,aroma,personalizavel,preco,estoque,status)
SELECT 'Cheirinho personalizado POISON',
       'Aromatizador automotivo personalizado. Escolha o aroma e a personalizacao pelo aplicativo.',
       'Aromatizadores','A escolher',1,25.00,20,'ativo'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM produtos WHERE nome='Cheirinho personalizado POISON'
);
