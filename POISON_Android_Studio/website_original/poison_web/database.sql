-- =============================================================
-- POISON ESTETICA AUTOMOTIVA
-- Banco de dados MySQL 5.6+ / MariaDB compativel
-- Sistema academico: PHP 8+, HTML, CSS, JavaScript e MySQL
-- Script consolidado: estrutura, dados, views, triggers, procedure e testes.
-- Execute uma unica vez em um banco limpo.
-- =============================================================

CREATE DATABASE IF NOT EXISTS poison_estetica
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;

USE poison_estetica;

-- =============================================================
-- 1. CLIENTES
-- =============================================================
CREATE TABLE IF NOT EXISTS clientes (
    id_cliente BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    tipo_pessoa ENUM('fisica','juridica') NOT NULL DEFAULT 'fisica',
    documento VARCHAR(18) NULL,
    telefone VARCHAR(20) NULL,
    email VARCHAR(150) NULL,
    cep VARCHAR(9) NULL,
    logradouro VARCHAR(150) NULL,
    numero VARCHAR(20) NULL,
    complemento VARCHAR(80) NULL,
    bairro VARCHAR(80) NULL,
    cidade VARCHAR(80) NULL,
    estado CHAR(2) NULL,
    status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_clientes_documento UNIQUE (documento),
    INDEX idx_clientes_nome (nome),
    INDEX idx_clientes_status (status)
) ENGINE=InnoDB;

-- =============================================================
-- 2. VEICULOS
-- Um cliente pode possuir varios veiculos.
-- =============================================================
CREATE TABLE IF NOT EXISTS veiculos (
    id_veiculo BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente BIGINT UNSIGNED NOT NULL,
    placa VARCHAR(8) NOT NULL,
    marca VARCHAR(60) NOT NULL,
    modelo VARCHAR(80) NOT NULL,
    ano_fabricacao SMALLINT UNSIGNED NULL,
    ano_modelo SMALLINT UNSIGNED NULL,
    cor VARCHAR(40) NULL,
    tipo_veiculo ENUM('compacto','sedan','suv','picape','utilitario','van','motocicleta','outro') NOT NULL DEFAULT 'outro',
    observacoes TEXT NULL,
    status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_veiculos_placa UNIQUE (placa),
    CONSTRAINT uq_veiculos_id_cliente UNIQUE (id_veiculo, id_cliente),
    CONSTRAINT fk_veiculos_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_veiculos_cliente (id_cliente),
    INDEX idx_veiculos_modelo (marca, modelo)
) ENGINE=InnoDB;

-- =============================================================
-- 3. PROFISSIONAIS
-- =============================================================
CREATE TABLE IF NOT EXISTS profissionais (
    id_profissional BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    telefone VARCHAR(20) NULL,
    email VARCHAR(150) NULL,
    especialidade VARCHAR(100) NULL,
    status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_profissionais_email UNIQUE (email),
    INDEX idx_profissionais_nome (nome),
    INDEX idx_profissionais_status (status)
) ENGINE=InnoDB;

-- =============================================================
-- 4. CATEGORIAS DE SERVICOS AUTOMOTIVOS
-- =============================================================
CREATE TABLE IF NOT EXISTS categorias_servicos (
    id_categoria BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    descricao VARCHAR(255) NULL,
    CONSTRAINT uq_categorias_servicos_nome UNIQUE (nome)
) ENGINE=InnoDB;

-- =============================================================
-- 5. SERVICOS DA ESTETICA AUTOMOTIVA
-- valor_base e um valor de referencia; o valor final e salvo
-- no item do agendamento, podendo variar conforme o veiculo.
-- =============================================================
CREATE TABLE IF NOT EXISTS servicos (
    id_servico BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_categoria BIGINT UNSIGNED NOT NULL,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT NULL,
    duracao_minutos SMALLINT UNSIGNED NOT NULL,
    valor_base DECIMAL(10,2) NOT NULL,
    status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_servicos_categoria FOREIGN KEY (id_categoria)
        REFERENCES categorias_servicos(id_categoria)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT uq_servicos_categoria_nome UNIQUE (id_categoria, nome),
    CONSTRAINT chk_servicos_duracao CHECK (duracao_minutos > 0),
    CONSTRAINT chk_servicos_valor CHECK (valor_base >= 0),
    INDEX idx_servicos_nome (nome),
    INDEX idx_servicos_status (status)
) ENGINE=InnoDB;

-- =============================================================
-- 6. COMBOS
-- =============================================================
CREATE TABLE IF NOT EXISTS combos (
    id_combo BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT NULL,
    preco_combo DECIMAL(10,2) NOT NULL,
    validade_inicio DATE NULL,
    validade_fim DATE NULL,
    status ENUM('ativo','inativo') NOT NULL DEFAULT 'inativo',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_combos_nome UNIQUE (nome),
    CONSTRAINT chk_combos_preco CHECK (preco_combo >= 0),
    CONSTRAINT chk_combos_validade CHECK (
        (validade_inicio IS NULL AND validade_fim IS NULL)
        OR (validade_inicio IS NOT NULL AND validade_fim IS NOT NULL AND validade_fim >= validade_inicio)
    ),
    INDEX idx_combos_status_validade (status, validade_inicio, validade_fim)
) ENGINE=InnoDB;

-- =============================================================
-- 7. COMBO_SERVICOS (N:N)
-- =============================================================
CREATE TABLE IF NOT EXISTS combo_servicos (
    id_combo BIGINT UNSIGNED NOT NULL,
    id_servico BIGINT UNSIGNED NOT NULL,
    quantidade TINYINT UNSIGNED NOT NULL DEFAULT 1,
    preco_individual_referencia DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_combo, id_servico),
    CONSTRAINT fk_combo_servicos_combo FOREIGN KEY (id_combo)
        REFERENCES combos(id_combo)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_combo_servicos_servico FOREIGN KEY (id_servico)
        REFERENCES servicos(id_servico)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_combo_quantidade CHECK (quantidade >= 1),
    CONSTRAINT chk_combo_preco_individual CHECK (preco_individual_referencia >= 0),
    INDEX idx_combo_servicos_servico (id_servico)
) ENGINE=InnoDB;

-- =============================================================
-- 8. PROMOCOES
-- =============================================================
CREATE TABLE IF NOT EXISTS promocoes (
    id_promocao BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    descricao TEXT NULL,
    tipo_desconto ENUM('percentual','valor') NOT NULL,
    valor_desconto DECIMAL(10,2) NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    status ENUM('ativa','inativa') NOT NULL DEFAULT 'ativa',
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_promocoes_desconto CHECK (
        valor_desconto > 0 AND (tipo_desconto <> 'percentual' OR valor_desconto <= 100)
    ),
    CONSTRAINT chk_promocoes_vigencia CHECK (data_fim >= data_inicio),
    INDEX idx_promocoes_vigencia (status, data_inicio, data_fim)
) ENGINE=InnoDB;

-- =============================================================
-- 9. PROMOCAO_SERVICOS (N:N)
-- =============================================================
CREATE TABLE IF NOT EXISTS promocao_servicos (
    id_promocao BIGINT UNSIGNED NOT NULL,
    id_servico BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (id_promocao, id_servico),
    CONSTRAINT fk_promo_servicos_promocao FOREIGN KEY (id_promocao)
        REFERENCES promocoes(id_promocao)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_promo_servicos_servico FOREIGN KEY (id_servico)
        REFERENCES servicos(id_servico)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_promo_servicos_servico (id_servico)
) ENGINE=InnoDB;

-- =============================================================
-- 10. PROMOCAO_COMBOS (N:N)
-- =============================================================
CREATE TABLE IF NOT EXISTS promocao_combos (
    id_promocao BIGINT UNSIGNED NOT NULL,
    id_combo BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (id_promocao, id_combo),
    CONSTRAINT fk_promo_combos_promocao FOREIGN KEY (id_promocao)
        REFERENCES promocoes(id_promocao)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_promo_combos_combo FOREIGN KEY (id_combo)
        REFERENCES combos(id_combo)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_promo_combos_combo (id_combo)
) ENGINE=InnoDB;

-- =============================================================
-- 11. PROMOCAO_DIAS_SEMANA
-- 1=domingo, 2=segunda, ..., 7=sabado
-- =============================================================
CREATE TABLE IF NOT EXISTS promocao_dias_semana (
    id_promocao BIGINT UNSIGNED NOT NULL,
    dia_semana TINYINT UNSIGNED NOT NULL,
    PRIMARY KEY (id_promocao, dia_semana),
    CONSTRAINT fk_promo_dias_promocao FOREIGN KEY (id_promocao)
        REFERENCES promocoes(id_promocao)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT chk_promo_dia CHECK (dia_semana BETWEEN 1 AND 7)
) ENGINE=InnoDB;

-- =============================================================
-- 12. AGENDAMENTOS
-- Cada agendamento pertence a um cliente e a um veiculo dele.
-- id_combo e opcional. Os servicos efetivos ficam em
-- agendamento_servicos para permitir varios servicos por visita.
-- =============================================================
CREATE TABLE IF NOT EXISTS agendamentos (
    id_agendamento BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_cliente BIGINT UNSIGNED NOT NULL,
    id_veiculo BIGINT UNSIGNED NOT NULL,
    id_profissional BIGINT UNSIGNED NULL,
    id_combo BIGINT UNSIGNED NULL,
    data_hora_inicio DATETIME NOT NULL,
    data_hora_fim DATETIME NOT NULL,
    status ENUM('orcamento','agendado','confirmado','em_execucao','concluido','cancelado','faltou')
        NOT NULL DEFAULT 'agendado',
    observacoes TEXT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_agendamento_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_agendamento_veiculo_cliente FOREIGN KEY (id_veiculo, id_cliente)
        REFERENCES veiculos(id_veiculo, id_cliente)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_agendamento_profissional FOREIGN KEY (id_profissional)
        REFERENCES profissionais(id_profissional)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_agendamento_combo FOREIGN KEY (id_combo)
        REFERENCES combos(id_combo)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_agendamento_periodo CHECK (data_hora_fim > data_hora_inicio),
    INDEX idx_agendamento_inicio_status (data_hora_inicio, status),
    INDEX idx_agendamento_cliente (id_cliente, data_hora_inicio),
    INDEX idx_agendamento_veiculo (id_veiculo, data_hora_inicio),
    INDEX idx_agendamento_profissional (id_profissional, data_hora_inicio)
) ENGINE=InnoDB;

-- =============================================================
-- 13. AGENDAMENTO_SERVICOS (N:N)
-- Guarda preco e duracao praticados na data do atendimento.
-- O valor pode variar pelo porte/condicao do veiculo.
-- =============================================================
CREATE TABLE IF NOT EXISTS agendamento_servicos (
    id_agendamento BIGINT UNSIGNED NOT NULL,
    id_servico BIGINT UNSIGNED NOT NULL,
    duracao_minutos SMALLINT UNSIGNED NOT NULL,
    valor_cobrado DECIMAL(10,2) NOT NULL,
    observacoes VARCHAR(255) NULL,
    PRIMARY KEY (id_agendamento, id_servico),
    CONSTRAINT fk_agendamento_servicos_agendamento FOREIGN KEY (id_agendamento)
        REFERENCES agendamentos(id_agendamento)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_agendamento_servicos_servico FOREIGN KEY (id_servico)
        REFERENCES servicos(id_servico)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT chk_agendamento_servico_duracao CHECK (duracao_minutos > 0),
    CONSTRAINT chk_agendamento_servico_valor CHECK (valor_cobrado >= 0),
    INDEX idx_agendamento_servicos_servico (id_servico)
) ENGINE=InnoDB;

-- =============================================================
-- 14. CATEGORIAS FINANCEIRAS
-- =============================================================
CREATE TABLE IF NOT EXISTS categorias_financeiras (
    id_categoria_financeira BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(80) NOT NULL,
    tipo ENUM('entrada','saida') NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_categoria_financeira UNIQUE (nome, tipo),
    INDEX idx_categoria_financeira_tipo (tipo)
) ENGINE=InnoDB;

-- =============================================================
-- 15. MOVIMENTACOES FINANCEIRAS
-- =============================================================
CREATE TABLE IF NOT EXISTS movimentacoes_financeiras (
    id_movimentacao BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_categoria_financeira BIGINT UNSIGNED NOT NULL,
    id_cliente BIGINT UNSIGNED NULL,
    id_agendamento BIGINT UNSIGNED NULL,
    descricao VARCHAR(255) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    data_movimentacao DATETIME NOT NULL,
    data_competencia DATE NOT NULL,
    status ENUM('prevista','confirmada','cancelada') NOT NULL DEFAULT 'confirmada',
    forma_pagamento ENUM('dinheiro','pix','cartao_credito','cartao_debito','transferencia','outro') NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_mov_categoria FOREIGN KEY (id_categoria_financeira)
        REFERENCES categorias_financeiras(id_categoria_financeira)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mov_cliente FOREIGN KEY (id_cliente)
        REFERENCES clientes(id_cliente)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_mov_agendamento FOREIGN KEY (id_agendamento)
        REFERENCES agendamentos(id_agendamento)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT chk_mov_valor CHECK (valor > 0),
    INDEX idx_mov_data_status (data_movimentacao, status),
    INDEX idx_mov_competencia (data_competencia),
    INDEX idx_mov_categoria_data (id_categoria_financeira, data_movimentacao)
) ENGINE=InnoDB;

-- =============================================================

-- =============================================================
-- 02 - DADOS DE EXEMPLO - POISON ESTETICA AUTOMOTIVA
-- Execute depois de 01_estrutura.sql
-- =============================================================

USE poison_estetica;

-- DADOS DE EXEMPLO: POISON ESTETICA AUTOMOTIVA
-- =============================================================

INSERT INTO clientes
(id_cliente,nome,tipo_pessoa,documento,telefone,email,cidade,estado,status)
VALUES
(1,'Ana Souza','fisica','111.111.111-11','(27) 99911-1111','ana@email.com','Serra','ES','ativo'),
(2,'Bruno Lima','fisica','222.222.222-22','(27) 99922-2222','bruno@email.com','Vitoria','ES','ativo'),
(3,'Carla Mendes','fisica','333.333.333-33','(27) 99933-3333','carla@email.com','Vila Velha','ES','ativo'),
(4,'Delta Comercio Ltda.','juridica','12.345.678/0001-90','(27) 3333-4444','contato@delta.com','Serra','ES','ativo'),
(5,'Eduardo Reis','fisica','555.555.555-55','(27) 99955-5555','eduardo@email.com','Cariacica','ES','inativo');

INSERT INTO veiculos
(id_veiculo,id_cliente,placa,marca,modelo,ano_fabricacao,ano_modelo,cor,tipo_veiculo,status)
VALUES
(1,1,'ABC1D23','Honda','Civic',2023,2023,'Preto','sedan','ativo'),
(2,2,'DEF2G34','Toyota','Corolla',2022,2023,'Prata','sedan','ativo'),
(3,3,'GHI3J45','Jeep','Compass',2024,2024,'Branco','suv','ativo'),
(4,4,'JKL4M56','Chevrolet','S10',2021,2022,'Preto','picape','ativo'),
(5,5,'MNO5P67','Volkswagen','Polo',2020,2021,'Vermelho','compacto','ativo');

INSERT INTO profissionais
(id_profissional,nome,telefone,email,especialidade,status)
VALUES
(1,'Marina Costa','(27) 98811-1111','marina@poison.com','Lavagem e detalhamento','ativo'),
(2,'Rafael Alves','(27) 98822-2222','rafael@poison.com','Polimento tecnico','ativo'),
(3,'Juliana Prado','(27) 98833-3333','juliana@poison.com','Higienizacao interna','ativo'),
(4,'Pedro Nunes','(27) 98844-4444','pedro@poison.com','Vitrificacao e protecao','ativo'),
(5,'Sofia Martins','(27) 98855-5555','sofia@poison.com','Revitalizacao automotiva','inativo');

INSERT INTO categorias_servicos (id_categoria,nome,descricao)
VALUES
(1,'Lavagem e detalhamento','Lavagem tecnica e detalhamento externo'),
(2,'Higienizacao','Limpeza profunda de interior e componentes'),
(3,'Polimento','Correcao de pintura e brilho'),
(4,'Protecao de pintura','Ceras, selantes e vitrificacao'),
(5,'Estetica e restauracao','Revitalizacao de farois e acabamentos');

INSERT INTO servicos
(id_servico,id_categoria,nome,descricao,duracao_minutos,valor_base,status)
VALUES
(1,1,'Lavagem tecnica detalhada','Lavagem externa com limpeza cuidadosa de rodas, caixas de roda e acabamento.',90,120.00,'ativo'),
(2,2,'Higienizacao interna completa','Limpeza detalhada de bancos, carpetes, teto, paineis e superficies internas.',240,350.00,'ativo'),
(3,3,'Polimento tecnico','Correcao de defeitos leves e realce do brilho da pintura.',360,650.00,'ativo'),
(4,4,'Vitrificacao de pintura','Aplicacao de protecao na pintura conforme preparacao e produto escolhido.',480,900.00,'ativo'),
(5,5,'Revitalizacao de farois','Restauracao da transparencia dos farois.',120,180.00,'ativo'),
(6,1,'Descontaminacao de pintura','Remocao de contaminantes aderidos a superficie.',120,220.00,'ativo'),
(7,2,'Limpeza tecnica do motor','Limpeza cuidadosa do compartimento do motor, com procedimento adequado.',90,200.00,'ativo');

INSERT INTO combos
(id_combo,nome,descricao,preco_combo,validade_inicio,validade_fim,status)
VALUES
(1,'Combo Brilho Poison','Lavagem tecnica + descontaminacao da pintura.',290.00,CURRENT_DATE - INTERVAL 10 DAY,CURRENT_DATE + INTERVAL 60 DAY,'inativo'),
(2,'Combo Interior Renovado','Higienizacao interna + limpeza tecnica do motor.',490.00,CURRENT_DATE - INTERVAL 10 DAY,CURRENT_DATE + INTERVAL 60 DAY,'inativo'),
(3,'Combo Protecao Premium','Polimento tecnico + vitrificacao da pintura.',1450.00,CURRENT_DATE - INTERVAL 10 DAY,CURRENT_DATE + INTERVAL 60 DAY,'inativo'),
(4,'Combo Visao Renovada','Lavagem tecnica + revitalizacao dos farois.',260.00,CURRENT_DATE - INTERVAL 10 DAY,CURRENT_DATE + INTERVAL 60 DAY,'inativo'),
(5,'Combo Estetica Completa','Higienizacao interna + polimento tecnico.',900.00,CURRENT_DATE - INTERVAL 10 DAY,CURRENT_DATE + INTERVAL 60 DAY,'inativo');

INSERT INTO combo_servicos (id_combo,id_servico,quantidade,preco_individual_referencia)
VALUES
(1,1,1,120.00),(1,6,1,220.00),
(2,2,1,350.00),(2,7,1,200.00),
(3,3,1,650.00),(3,4,1,900.00),
(4,1,1,120.00),(4,5,1,180.00),
(5,2,1,350.00),(5,3,1,650.00);

UPDATE combos SET status='ativo' WHERE id_combo BETWEEN 1 AND 5;

INSERT INTO promocoes
(id_promocao,nome,descricao,tipo_desconto,valor_desconto,data_inicio,data_fim,status)
VALUES
(1,'Segunda do Brilho','Desconto no Combo Brilho Poison.','percentual',10.00,CURRENT_DATE - INTERVAL 7 DAY,CURRENT_DATE + INTERVAL 30 DAY,'ativa'),
(2,'Interior em Dia','Desconto no servico de higienizacao interna.','percentual',12.00,CURRENT_DATE - INTERVAL 7 DAY,CURRENT_DATE + INTERVAL 30 DAY,'ativa'),
(3,'Semana da Protecao','Desconto fixo no Combo Protecao Premium.','valor',100.00,CURRENT_DATE - INTERVAL 7 DAY,CURRENT_DATE + INTERVAL 30 DAY,'ativa'),
(4,'Farol Novo','Desconto na revitalizacao de farois.','percentual',15.00,CURRENT_DATE - INTERVAL 7 DAY,CURRENT_DATE + INTERVAL 30 DAY,'ativa'),
(5,'Quinta Poison','Desconto no Combo Estetica Completa.','valor',50.00,CURRENT_DATE - INTERVAL 7 DAY,CURRENT_DATE + INTERVAL 30 DAY,'ativa');

INSERT INTO promocao_servicos (id_promocao,id_servico)
VALUES (1,1),(2,2),(3,4),(4,5),(5,3);

INSERT INTO promocao_combos (id_promocao,id_combo)
VALUES (1,1),(2,2),(3,3),(4,4),(5,5);

INSERT INTO promocao_dias_semana (id_promocao,dia_semana)
VALUES
(1,2),(1,3),(1,4),(1,5),(1,6),
(2,2),(2,3),(2,4),(2,5),(2,6),
(3,3),(3,4),(3,5),
(4,2),(4,3),(4,4),(4,5),(4,6),
(5,5);

-- Agendamentos de exemplo em datas futuras relativas a execucao.
INSERT INTO agendamentos
(id_agendamento,id_cliente,id_veiculo,id_profissional,id_combo,data_hora_inicio,data_hora_fim,status,observacoes)
VALUES
(1,1,1,1,NULL,DATE_ADD(CURRENT_DATE,INTERVAL 1 DAY)+INTERVAL 9 HOUR,DATE_ADD(CURRENT_DATE,INTERVAL 1 DAY)+INTERVAL 10 HOUR+INTERVAL 30 MINUTE,'confirmado','Honda Civic preto: lavagem detalhada.'),
(2,2,2,3,NULL,DATE_ADD(CURRENT_DATE,INTERVAL 1 DAY)+INTERVAL 13 HOUR,DATE_ADD(CURRENT_DATE,INTERVAL 1 DAY)+INTERVAL 17 HOUR,'agendado','Toyota Corolla: higienizacao interna.'),
(3,3,3,2,3,DATE_ADD(CURRENT_DATE,INTERVAL 2 DAY)+INTERVAL 8 HOUR,DATE_ADD(CURRENT_DATE,INTERVAL 2 DAY)+INTERVAL 22 HOUR,'agendado','Jeep Compass: Combo Protecao Premium.'),
(4,4,4,4,1,DATE_ADD(CURRENT_DATE,INTERVAL 3 DAY)+INTERVAL 9 HOUR,DATE_ADD(CURRENT_DATE,INTERVAL 3 DAY)+INTERVAL 12 HOUR+INTERVAL 30 MINUTE,'agendado','Chevrolet S10: Combo Brilho Poison.'),
(5,5,5,NULL,NULL,DATE_ADD(CURRENT_DATE,INTERVAL 4 DAY)+INTERVAL 14 HOUR,DATE_ADD(CURRENT_DATE,INTERVAL 4 DAY)+INTERVAL 16 HOUR,'cancelado','Agendamento cancelado pelo cliente.');

INSERT INTO agendamento_servicos
(id_agendamento,id_servico,duracao_minutos,valor_cobrado,observacoes)
VALUES
(1,1,90,120.00,'Valor de referencia; confirmar conforme porte e estado do veiculo.'),
(2,2,240,350.00,'Higienizacao interna completa.'),
(3,3,360,600.00,'Item do Combo Protecao Premium.'),
(3,4,480,850.00,'Item do Combo Protecao Premium; valores distribuidos para totalizar o combo.'),
(4,1,90,110.00,'Item do Combo Brilho Poison.'),
(4,6,120,180.00,'Item do Combo Brilho Poison.'),
(5,5,120,180.00,'Servico previsto antes do cancelamento.');

INSERT INTO categorias_financeiras
(id_categoria_financeira,nome,tipo,ativo)
VALUES
(1,'Servicos automotivos','entrada',TRUE),
(2,'Venda de combos','entrada',TRUE),
(3,'Outras receitas','entrada',TRUE),
(4,'Produtos e insumos','saida',TRUE),
(5,'Aluguel e estrutura','saida',TRUE),
(6,'Marketing','saida',TRUE);

INSERT INTO movimentacoes_financeiras
(id_movimentacao,id_categoria_financeira,id_cliente,id_agendamento,descricao,valor,data_movimentacao,data_competencia,status,forma_pagamento)
VALUES
(1,1,1,1,'Sinal - lavagem tecnica detalhada',60.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','pix'),
(2,1,2,2,'Sinal - higienizacao interna',100.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','cartao_credito'),
(3,2,3,3,'Sinal - Combo Protecao Premium',300.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','pix'),
(4,2,4,4,'Sinal - Combo Brilho Poison',100.00,CURRENT_TIMESTAMP,CURRENT_DATE,'prevista','pix'),
(5,4,NULL,NULL,'Compra de shampoo automotivo e microfibras',280.50,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','pix'),
(6,4,NULL,NULL,'Compra de compostos para polimento',450.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','cartao_credito'),
(7,5,NULL,NULL,'Aluguel do espaco da estetica',1800.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','transferencia'),
(8,6,NULL,NULL,'Divulgacao da Poison nas redes sociais',150.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','cartao_credito'),
(9,3,NULL,NULL,'Venda de produto de cuidado automotivo',85.00,CURRENT_TIMESTAMP,CURRENT_DATE,'confirmada','dinheiro'),
(10,1,3,3,'Parcela final - Combo Protecao Premium',1150.00,CURRENT_TIMESTAMP,CURRENT_DATE,'prevista','pix');

-- =============================================================

-- =============================================================
-- 03 - VIEWS, TRIGGERS E PROCEDURE - POISON ESTETICA AUTOMOTIVA
-- Execute depois de 01_estrutura.sql e 02_dados_exemplo.sql
-- =============================================================

USE poison_estetica;

-- VIEWS
-- =============================================================

-- 1. Fluxo de caixa diario (somente movimentacoes confirmadas).
CREATE OR REPLACE VIEW vw_fluxo_caixa AS
SELECT
    DATE(m.data_movimentacao) AS dia,
    SUM(CASE WHEN c.tipo='entrada' THEN m.valor ELSE 0 END) AS total_entradas,
    SUM(CASE WHEN c.tipo='saida' THEN m.valor ELSE 0 END) AS total_saidas,
    SUM(CASE WHEN c.tipo='entrada' THEN m.valor ELSE -m.valor END) AS resultado_dia
FROM movimentacoes_financeiras m
INNER JOIN categorias_financeiras c ON c.id_categoria_financeira=m.id_categoria_financeira
WHERE m.status='confirmada'
GROUP BY DATE(m.data_movimentacao);

-- 2. Saldo consolidado.
CREATE OR REPLACE VIEW vw_saldo_financeiro AS
SELECT
    COALESCE(SUM(CASE WHEN c.tipo='entrada' THEN m.valor ELSE 0 END),0.00) AS total_entradas,
    COALESCE(SUM(CASE WHEN c.tipo='saida' THEN m.valor ELSE 0 END),0.00) AS total_saidas,
    COALESCE(SUM(CASE WHEN c.tipo='entrada' THEN m.valor ELSE -m.valor END),0.00) AS saldo
FROM movimentacoes_financeiras m
INNER JOIN categorias_financeiras c ON c.id_categoria_financeira=m.id_categoria_financeira
WHERE m.status='confirmada';

-- 3. Agendamentos da semana com cliente, veiculo e servicos.
CREATE OR REPLACE VIEW vw_agendamentos_semana AS
SELECT
    a.id_agendamento,
    a.data_hora_inicio,
    a.data_hora_fim,
    a.status,
    c.nome AS cliente,
    v.placa,
    v.marca,
    v.modelo,
    v.cor,
    p.nome AS profissional,
    co.nome AS combo,
    GROUP_CONCAT(DISTINCT s.nome ORDER BY s.nome SEPARATOR ', ') AS servicos
FROM agendamentos a
INNER JOIN clientes c ON c.id_cliente=a.id_cliente
INNER JOIN veiculos v ON v.id_veiculo=a.id_veiculo
LEFT JOIN profissionais p ON p.id_profissional=a.id_profissional
LEFT JOIN combos co ON co.id_combo=a.id_combo
LEFT JOIN agendamento_servicos ats ON ats.id_agendamento=a.id_agendamento
LEFT JOIN servicos s ON s.id_servico=ats.id_servico
WHERE YEARWEEK(a.data_hora_inicio,1)=YEARWEEK(CURRENT_DATE,1)
GROUP BY a.id_agendamento,a.data_hora_inicio,a.data_hora_fim,a.status,c.nome,
         v.placa,v.marca,v.modelo,v.cor,p.nome,co.nome;

-- 4. Promocoes vigentes no dia atual e validas para o dia da semana.
CREATE OR REPLACE VIEW vw_promocoes_ativas AS
SELECT
    p.id_promocao,
    p.nome,
    p.tipo_desconto,
    p.valor_desconto,
    p.data_inicio,
    p.data_fim,
    GROUP_CONCAT(DISTINCT s.nome ORDER BY s.nome SEPARATOR ', ') AS servicos_participantes,
    GROUP_CONCAT(DISTINCT co.nome ORDER BY co.nome SEPARATOR ', ') AS combos_participantes
FROM promocoes p
LEFT JOIN promocao_servicos ps ON ps.id_promocao=p.id_promocao
LEFT JOIN servicos s ON s.id_servico=ps.id_servico
LEFT JOIN promocao_combos pc ON pc.id_promocao=p.id_promocao
LEFT JOIN combos co ON co.id_combo=pc.id_combo
WHERE p.status='ativa'
  AND CURRENT_DATE BETWEEN p.data_inicio AND p.data_fim
  AND EXISTS (
      SELECT 1 FROM promocao_dias_semana pd
      WHERE pd.id_promocao=p.id_promocao
        AND pd.dia_semana=DAYOFWEEK(CURRENT_DATE)
  )
GROUP BY p.id_promocao,p.nome,p.tipo_desconto,p.valor_desconto,p.data_inicio,p.data_fim;

-- 5. Comparativo de preco individual e preco do combo.
CREATE OR REPLACE VIEW vw_combos_precos AS
SELECT
    co.id_combo,
    co.nome,
    co.preco_combo,
    COALESCE(SUM(cs.quantidade*cs.preco_individual_referencia),0.00) AS soma_precos_individuais,
    COALESCE(SUM(cs.quantidade*cs.preco_individual_referencia),0.00)-co.preco_combo AS economia,
    COUNT(cs.id_servico) AS quantidade_tipos_servico
FROM combos co
LEFT JOIN combo_servicos cs ON cs.id_combo=co.id_combo
GROUP BY co.id_combo,co.nome,co.preco_combo;

-- 6. Historico individual por veiculo.
-- Os valores dos servicos sao agregados aqui; os pagamentos ficam em
-- consulta separada para evitar duplicar valores em atendimentos com varios servicos.
CREATE OR REPLACE VIEW vw_historico_veiculos AS
SELECT
    v.id_veiculo,
    v.placa,
    v.marca,
    v.modelo,
    v.cor,
    c.id_cliente,
    c.nome AS cliente,
    a.id_agendamento,
    a.data_hora_inicio,
    a.data_hora_fim,
    a.status,
    a.observacoes,
    p.nome AS profissional,
    co.nome AS combo,
    GROUP_CONCAT(DISTINCT s.nome ORDER BY s.nome SEPARATOR ' / ') AS servicos,
    COALESCE(SUM(ats.valor_cobrado), 0.00) AS total_servicos,
    COUNT(DISTINCT ats.id_servico) AS quantidade_servicos
FROM veiculos v
INNER JOIN clientes c ON c.id_cliente = v.id_cliente
INNER JOIN agendamentos a ON a.id_veiculo = v.id_veiculo
LEFT JOIN profissionais p ON p.id_profissional = a.id_profissional
LEFT JOIN combos co ON co.id_combo = a.id_combo
LEFT JOIN agendamento_servicos ats ON ats.id_agendamento = a.id_agendamento
LEFT JOIN servicos s ON s.id_servico = ats.id_servico
GROUP BY
    v.id_veiculo, v.placa, v.marca, v.modelo, v.cor,
    c.id_cliente, c.nome, a.id_agendamento, a.data_hora_inicio,
    a.data_hora_fim, a.status, a.observacoes, p.nome, co.nome;

-- 7. Totais financeiros por atendimento, somente confirmados.
CREATE OR REPLACE VIEW vw_pagamentos_agendamentos AS
SELECT
    mf.id_agendamento,
    COALESCE(SUM(CASE WHEN cf.tipo = 'entrada' AND mf.status = 'confirmada'
                      THEN mf.valor ELSE 0 END), 0.00) AS entradas_confirmadas,
    COALESCE(SUM(CASE WHEN cf.tipo = 'saida' AND mf.status = 'confirmada'
                      THEN mf.valor ELSE 0 END), 0.00) AS saidas_confirmadas,
    COUNT(mf.id_movimentacao) AS quantidade_lancamentos
FROM movimentacoes_financeiras mf
INNER JOIN categorias_financeiras cf
    ON cf.id_categoria_financeira = mf.id_categoria_financeira
WHERE mf.id_agendamento IS NOT NULL
GROUP BY mf.id_agendamento;

-- =============================================================
-- TRIGGERS: protecao da regra de no minimo 2 servicos por combo
-- =============================================================
DROP TRIGGER IF EXISTS trg_combos_criar_inativo;
DROP TRIGGER IF EXISTS trg_combos_validar_ativacao;
DROP TRIGGER IF EXISTS trg_combo_servicos_preservar_minimo;

DELIMITER $$
CREATE TRIGGER trg_combos_criar_inativo
BEFORE INSERT ON combos
FOR EACH ROW
BEGIN
    IF NEW.status='ativo' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Cadastre o combo inativo, associe pelo menos dois servicos e depois ative.';
    END IF;
END$$

CREATE TRIGGER trg_combos_validar_ativacao
BEFORE UPDATE ON combos
FOR EACH ROW
BEGIN
    DECLARE v_quantidade INT DEFAULT 0;
    IF NEW.status='ativo' THEN
        SELECT COUNT(*) INTO v_quantidade
        FROM combo_servicos WHERE id_combo=OLD.id_combo;
        IF v_quantidade<2 THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT='Um combo ativo precisa conter pelo menos dois servicos diferentes.';
        END IF;
    END IF;
END$$

CREATE TRIGGER trg_combo_servicos_preservar_minimo
BEFORE DELETE ON combo_servicos
FOR EACH ROW
BEGIN
    DECLARE v_status VARCHAR(10);
    DECLARE v_quantidade INT DEFAULT 0;
    SELECT status INTO v_status FROM combos WHERE id_combo=OLD.id_combo;
    SELECT COUNT(*) INTO v_quantidade FROM combo_servicos WHERE id_combo=OLD.id_combo;
    IF v_status='ativo' AND v_quantidade<=2 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT='Nao e permitido deixar combo ativo com menos de dois servicos.';
    END IF;
END$$
DELIMITER ;

-- =============================================================
-- PROCEDURE: relatorio financeiro por mes
-- =============================================================
DROP PROCEDURE IF EXISTS sp_relatorio_mensal;
DELIMITER $$
CREATE PROCEDURE sp_relatorio_mensal(
    IN p_ano SMALLINT UNSIGNED,
    IN p_mes TINYINT UNSIGNED
)
BEGIN
    IF p_mes<1 OR p_mes>12 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='O mes deve estar entre 1 e 12.';
    END IF;

    SELECT
        c.tipo,
        c.nome AS categoria,
        COUNT(m.id_movimentacao) AS quantidade_lancamentos,
        SUM(m.valor) AS total
    FROM movimentacoes_financeiras m
    INNER JOIN categorias_financeiras c
        ON c.id_categoria_financeira=m.id_categoria_financeira
    WHERE m.status='confirmada'
      AND YEAR(m.data_competencia)=p_ano
      AND MONTH(m.data_competencia)=p_mes
    GROUP BY c.tipo,c.nome
    ORDER BY c.tipo,c.nome;
END$$
DELIMITER ;

-- =============================================================

-- =============================================================
-- 04 - CONSULTAS DE TESTE - POISON ESTETICA AUTOMOTIVA
-- Execute depois dos scripts 01, 02 e 03.
-- =============================================================

USE poison_estetica;

-- Conferir as tabelas criadas.
SHOW TABLES;

-- Clientes cadastrados.
SELECT id_cliente, nome, telefone, email, status
FROM clientes
ORDER BY nome;

-- Veiculos e respectivos proprietarios.
SELECT v.id_veiculo, v.placa, v.marca, v.modelo, v.cor,
       c.nome AS proprietario
FROM veiculos v
INNER JOIN clientes c ON c.id_cliente = v.id_cliente
ORDER BY v.placa;

-- Servicos ativos e suas categorias.
SELECT s.id_servico, s.nome, cs.nome AS categoria,
       s.duracao_minutos, s.valor_base
FROM servicos s
INNER JOIN categorias_servicos cs ON cs.id_categoria = s.id_categoria
WHERE s.status = 'ativo'
ORDER BY cs.nome, s.nome;

-- Composicao dos combos e economia calculada.
SELECT id_combo, nome, preco_combo, soma_precos_individuais,
       economia, quantidade_tipos_servico
FROM vw_combos_precos
ORDER BY nome;

-- Saldo financeiro atual (somente lancamentos confirmados).
SELECT total_entradas, total_saidas, saldo
FROM vw_saldo_financeiro;

-- Fluxo de caixa por dia.
SELECT dia, total_entradas, total_saidas, resultado_dia
FROM vw_fluxo_caixa
ORDER BY dia DESC;

-- Agenda da semana.
SELECT id_agendamento, data_hora_inicio, data_hora_fim,
       cliente, placa, marca, modelo, profissional, combo, servicos, status
FROM vw_agendamentos_semana
ORDER BY data_hora_inicio;

-- Historico do Honda Civic de exemplo.
SELECT id_veiculo, placa, marca, modelo, cliente,
       id_agendamento, data_hora_inicio, status,
       profissional, combo, servicos, total_servicos
FROM vw_historico_veiculos
WHERE placa = 'ABC1D23'
ORDER BY data_hora_inicio DESC;

-- Pagamentos associados a cada agendamento.
SELECT id_agendamento, entradas_confirmadas,
       saidas_confirmadas, quantidade_lancamentos
FROM vw_pagamentos_agendamentos
ORDER BY id_agendamento;

-- Promocoes validas para a data atual.
SELECT id_promocao, nome, tipo_desconto, valor_desconto,
       data_inicio, data_fim, servicos_participantes, combos_participantes
FROM vw_promocoes_ativas;

-- Relatorio financeiro do mes atual.
CALL sp_relatorio_mensal(YEAR(CURRENT_DATE), MONTH(CURRENT_DATE));
