-- =====================================================================
-- POISON - BANCO DE DADOS COMPLETO DA ESTETICA AUTOMOTIVA
-- Compatibilidade: MySQL 5.6+ / MariaDB
-- Inclui: clientes, veiculos, catalogo completo de servicos, combos,
-- promocoes, agendamentos, orcamentos, produtos, pedidos, financeiro,
-- horarios, configuracoes do site e usuarios administrativos.
--
-- IMPORTANTE:
-- 1) Este arquivo NAO apaga o banco existente e usa CREATE TABLE IF NOT EXISTS.
-- 2) Os servicos e horarios inseridos abaixo sao dados iniciais editaveis.
-- 3) Nenhum administrador e criado com senha padrao. A senha deve ser salva
--    pelo PHP usando password_hash().
-- =====================================================================

CREATE DATABASE IF NOT EXISTS poison_estetica
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE poison_estetica;

SET NAMES utf8mb4;

-- =====================================================================
-- 1. USUARIOS QUE PODEM ACESSAR O PAINEL ADMINISTRATIVO
-- O cadastro precisa ser feito por um administrador autorizado no PHP.
-- =====================================================================
CREATE TABLE IF NOT EXISTS administradores (
  id_administrador BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  usuario VARCHAR(60) NOT NULL,
  email VARCHAR(150) DEFAULT NULL,
  senha_hash VARCHAR(255) NOT NULL,
  nivel_acesso ENUM('administrador','operador') NOT NULL DEFAULT 'operador',
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  ultimo_acesso DATETIME DEFAULT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_administrador),
  UNIQUE KEY uq_administradores_usuario (usuario),
  UNIQUE KEY uq_administradores_email (email),
  KEY idx_administradores_ativo (ativo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 2. CLIENTES
-- =====================================================================
CREATE TABLE IF NOT EXISTS clientes (
  id_cliente BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  tipo_pessoa ENUM('fisica','juridica') NOT NULL DEFAULT 'fisica',
  documento VARCHAR(18) DEFAULT NULL,
  telefone VARCHAR(20) DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  cep VARCHAR(9) DEFAULT NULL,
  logradouro VARCHAR(150) DEFAULT NULL,
  numero VARCHAR(20) DEFAULT NULL,
  complemento VARCHAR(80) DEFAULT NULL,
  bairro VARCHAR(80) DEFAULT NULL,
  cidade VARCHAR(80) DEFAULT NULL,
  estado CHAR(2) DEFAULT NULL,
  status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_cliente),
  UNIQUE KEY uq_clientes_documento (documento),
  KEY idx_clientes_nome (nome),
  KEY idx_clientes_telefone (telefone),
  KEY idx_clientes_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 3. VEICULOS DOS CLIENTES
-- =====================================================================
CREATE TABLE IF NOT EXISTS veiculos (
  id_veiculo BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cliente BIGINT UNSIGNED NOT NULL,
  placa VARCHAR(8) NOT NULL,
  marca VARCHAR(60) NOT NULL,
  modelo VARCHAR(80) NOT NULL,
  ano_fabricacao SMALLINT UNSIGNED DEFAULT NULL,
  ano_modelo SMALLINT UNSIGNED DEFAULT NULL,
  cor VARCHAR(40) DEFAULT NULL,
  tipo_veiculo ENUM('compacto','sedan','suv','picape','utilitario','van','motocicleta','outro') NOT NULL DEFAULT 'outro',
  observacoes TEXT DEFAULT NULL,
  status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_veiculo),
  UNIQUE KEY uq_veiculos_placa (placa),
  UNIQUE KEY uq_veiculos_id_cliente (id_veiculo,id_cliente),
  KEY idx_veiculos_cliente (id_cliente),
  KEY idx_veiculos_modelo (marca,modelo),
  CONSTRAINT fk_veiculos_cliente FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 4. PROFISSIONAIS
-- =====================================================================
CREATE TABLE IF NOT EXISTS profissionais (
  id_profissional BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  telefone VARCHAR(20) DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  especialidade VARCHAR(100) DEFAULT NULL,
  status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_profissional),
  UNIQUE KEY uq_profissionais_email (email),
  KEY idx_profissionais_nome (nome),
  KEY idx_profissionais_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 5. CATEGORIAS E CATALOGO DE SERVICOS
-- Novos servicos podem ser cadastrados pelo painel administrativo.
-- =====================================================================
CREATE TABLE IF NOT EXISTS categorias_servicos (
  id_categoria BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(80) NOT NULL,
  descricao VARCHAR(255) DEFAULT NULL,
  status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
  PRIMARY KEY (id_categoria),
  UNIQUE KEY uq_categorias_servicos_nome (nome)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS servicos (
  id_servico BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_categoria BIGINT UNSIGNED NOT NULL,
  nome VARCHAR(120) NOT NULL,
  descricao TEXT DEFAULT NULL,
  duracao_minutos SMALLINT UNSIGNED NOT NULL DEFAULT 60,
  valor_base DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  imagem VARCHAR(255) DEFAULT NULL,
  status ENUM('ativo','inativo') NOT NULL DEFAULT 'ativo',
  exibir_site TINYINT(1) NOT NULL DEFAULT 1,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_servico),
  UNIQUE KEY uq_servicos_categoria_nome (id_categoria,nome),
  KEY idx_servicos_nome (nome),
  KEY idx_servicos_status (status),
  KEY idx_servicos_categoria (id_categoria),
  CONSTRAINT fk_servicos_categoria FOREIGN KEY (id_categoria)
    REFERENCES categorias_servicos(id_categoria) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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

-- =====================================================================
-- 6. COMBOS E RELACAO DOS SERVICOS DO COMBO
-- =====================================================================
CREATE TABLE IF NOT EXISTS combos (
  id_combo BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  descricao TEXT DEFAULT NULL,
  preco_combo DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  validade_inicio DATE DEFAULT NULL,
  validade_fim DATE DEFAULT NULL,
  status ENUM('ativo','inativo') NOT NULL DEFAULT 'inativo',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_combo),
  UNIQUE KEY uq_combos_nome (nome),
  KEY idx_combos_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS combo_servicos (
  id_combo BIGINT UNSIGNED NOT NULL,
  id_servico BIGINT UNSIGNED NOT NULL,
  quantidade TINYINT UNSIGNED NOT NULL DEFAULT 1,
  preco_individual_referencia DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY (id_combo,id_servico),
  KEY idx_combo_servicos_servico (id_servico),
  CONSTRAINT fk_combo_servicos_combo FOREIGN KEY (id_combo)
    REFERENCES combos(id_combo) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_combo_servicos_servico FOREIGN KEY (id_servico)
    REFERENCES servicos(id_servico) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 7. PROMOCOES
-- =====================================================================
CREATE TABLE IF NOT EXISTS promocoes (
  id_promocao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  descricao TEXT DEFAULT NULL,
  tipo_desconto ENUM('percentual','valor') NOT NULL,
  valor_desconto DECIMAL(10,2) NOT NULL,
  data_inicio DATE NOT NULL,
  data_fim DATE NOT NULL,
  status ENUM('ativa','inativa') NOT NULL DEFAULT 'ativa',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_promocao),
  KEY idx_promocoes_vigencia (status,data_inicio,data_fim)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS promocao_servicos (
  id_promocao BIGINT UNSIGNED NOT NULL,
  id_servico BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (id_promocao,id_servico),
  KEY idx_promocao_servicos_servico (id_servico),
  CONSTRAINT fk_promo_servicos_promocao FOREIGN KEY (id_promocao)
    REFERENCES promocoes(id_promocao) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_promo_servicos_servico FOREIGN KEY (id_servico)
    REFERENCES servicos(id_servico) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS promocao_combos (
  id_promocao BIGINT UNSIGNED NOT NULL,
  id_combo BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (id_promocao,id_combo),
  KEY idx_promocao_combos_combo (id_combo),
  CONSTRAINT fk_promo_combos_promocao FOREIGN KEY (id_promocao)
    REFERENCES promocoes(id_promocao) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_promo_combos_combo FOREIGN KEY (id_combo)
    REFERENCES combos(id_combo) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS promocao_dias_semana (
  id_promocao BIGINT UNSIGNED NOT NULL,
  dia_semana TINYINT UNSIGNED NOT NULL,
  PRIMARY KEY (id_promocao,dia_semana),
  CONSTRAINT fk_promo_dias_promocao FOREIGN KEY (id_promocao)
    REFERENCES promocoes(id_promocao) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 8. AGENDAMENTOS E ITENS DO AGENDAMENTO
-- =====================================================================
CREATE TABLE IF NOT EXISTS agendamentos (
  id_agendamento BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cliente BIGINT UNSIGNED NOT NULL,
  id_veiculo BIGINT UNSIGNED NOT NULL,
  id_profissional BIGINT UNSIGNED DEFAULT NULL,
  id_combo BIGINT UNSIGNED DEFAULT NULL,
  data_hora_inicio DATETIME NOT NULL,
  data_hora_fim DATETIME NOT NULL,
  status ENUM('orcamento','agendado','confirmado','em_execucao','concluido','cancelado','faltou') NOT NULL DEFAULT 'agendado',
  observacoes TEXT DEFAULT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_agendamento),
  KEY idx_agendamento_inicio_status (data_hora_inicio,status),
  KEY idx_agendamento_cliente (id_cliente,data_hora_inicio),
  KEY idx_agendamento_veiculo (id_veiculo,data_hora_inicio),
  KEY idx_agendamento_profissional (id_profissional,data_hora_inicio),
  CONSTRAINT fk_agendamento_cliente FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_agendamento_veiculo_cliente FOREIGN KEY (id_veiculo,id_cliente)
    REFERENCES veiculos(id_veiculo,id_cliente) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_agendamento_profissional FOREIGN KEY (id_profissional)
    REFERENCES profissionais(id_profissional) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_agendamento_combo FOREIGN KEY (id_combo)
    REFERENCES combos(id_combo) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS agendamento_servicos (
  id_agendamento BIGINT UNSIGNED NOT NULL,
  id_servico BIGINT UNSIGNED NOT NULL,
  duracao_minutos SMALLINT UNSIGNED NOT NULL,
  valor_cobrado DECIMAL(10,2) NOT NULL,
  observacoes VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id_agendamento,id_servico),
  KEY idx_agendamento_servicos_servico (id_servico),
  CONSTRAINT fk_agendamento_servicos_agendamento FOREIGN KEY (id_agendamento)
    REFERENCES agendamentos(id_agendamento) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_agendamento_servicos_servico FOREIGN KEY (id_servico)
    REFERENCES servicos(id_servico) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 9. ORCAMENTOS E SERVICOS ORCADOS
-- =====================================================================
CREATE TABLE IF NOT EXISTS orcamentos (
  id_orcamento BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_cliente BIGINT UNSIGNED DEFAULT NULL,
  id_veiculo BIGINT UNSIGNED DEFAULT NULL,
  nome_solicitante VARCHAR(120) NOT NULL,
  telefone VARCHAR(20) NOT NULL,
  email VARCHAR(150) DEFAULT NULL,
  descricao_necessidade TEXT NOT NULL,
  fotos_referencias TEXT DEFAULT NULL,
  status ENUM('novo','em_analise','enviado','aprovado','recusado','expirado') NOT NULL DEFAULT 'novo',
  valor_total DECIMAL(10,2) DEFAULT NULL,
  validade_ate DATE DEFAULT NULL,
  observacoes_internas TEXT DEFAULT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  atualizado_em TIMESTAMP NULL DEFAULT NULL,
  PRIMARY KEY (id_orcamento),
  KEY idx_orcamentos_status_data (status,criado_em),
  KEY idx_orcamentos_telefone (telefone),
  CONSTRAINT fk_orcamento_cliente FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_orcamento_veiculo FOREIGN KEY (id_veiculo)
    REFERENCES veiculos(id_veiculo) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS orcamento_servicos (
  id_orcamento BIGINT UNSIGNED NOT NULL,
  id_servico BIGINT UNSIGNED NOT NULL,
  quantidade SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  valor_unitario DECIMAL(10,2) DEFAULT NULL,
  observacoes VARCHAR(255) DEFAULT NULL,
  PRIMARY KEY (id_orcamento,id_servico),
  KEY idx_orcamento_servicos_servico (id_servico),
  CONSTRAINT fk_orcamento_servicos_orcamento FOREIGN KEY (id_orcamento)
    REFERENCES orcamentos(id_orcamento) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_orcamento_servicos_servico FOREIGN KEY (id_servico)
    REFERENCES servicos(id_servico) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS orcamento_anexos (
  id_anexo BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_orcamento BIGINT UNSIGNED NOT NULL,
  caminho_arquivo VARCHAR(255) NOT NULL,
  nome_original VARCHAR(180) DEFAULT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_anexo),
  KEY idx_orcamento_anexos (id_orcamento),
  CONSTRAINT fk_orcamento_anexos_orcamento FOREIGN KEY (id_orcamento)
    REFERENCES orcamentos(id_orcamento) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 10. PRODUTOS, PEDIDOS E ITENS DO PEDIDO
-- Inclui cheirinhos personalizados e outros produtos automotivos.
-- =====================================================================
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
  KEY idx_pedido_status_data (status,criado_em),
  CONSTRAINT fk_pedido_cliente FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente) ON UPDATE CASCADE ON DELETE SET NULL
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
  CONSTRAINT fk_item_pedido FOREIGN KEY (id_pedido)
    REFERENCES pedidos(id_pedido) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_item_produto FOREIGN KEY (id_produto)
    REFERENCES produtos(id_produto) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Produto inicial demonstrativo. Pode ser alterado/removido no painel.
INSERT INTO produtos (nome,descricao,categoria,aroma,personalizavel,preco,estoque,status)
SELECT 'Cheirinho personalizado POISON','Aromatizador automotivo personalizado.','Aromatizadores','A escolher',1,25.00,20,'ativo'
FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM produtos WHERE nome='Cheirinho personalizado POISON');

-- =====================================================================
-- 11. HORARIOS DE FUNCIONAMENTO E BLOQUEIOS DA AGENDA
-- Horarios iniciais ilustrativos e editaveis no sistema.
-- dia_semana: 1=domingo, 2=segunda, ..., 7=sabado.
-- =====================================================================
CREATE TABLE IF NOT EXISTS horarios_funcionamento (
  id_horario INT UNSIGNED NOT NULL AUTO_INCREMENT,
  dia_semana TINYINT UNSIGNED NOT NULL,
  hora_abertura TIME DEFAULT NULL,
  hora_fechamento TIME DEFAULT NULL,
  fechado TINYINT(1) NOT NULL DEFAULT 0,
  PRIMARY KEY (id_horario),
  UNIQUE KEY uq_horario_dia (dia_semana)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO horarios_funcionamento (dia_semana,hora_abertura,hora_fechamento,fechado) VALUES
(1,NULL,NULL,1),
(2,'08:00:00','18:00:00',0),
(3,'08:00:00','18:00:00',0),
(4,'08:00:00','18:00:00',0),
(5,'08:00:00','18:00:00',0),
(6,'08:00:00','18:00:00',0),
(7,'08:00:00','13:00:00',0);

CREATE TABLE IF NOT EXISTS bloqueios_agenda (
  id_bloqueio BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  inicio DATETIME NOT NULL,
  fim DATETIME NOT NULL,
  motivo VARCHAR(180) DEFAULT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_bloqueio),
  KEY idx_bloqueios_periodo (inicio,fim)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 12. FINANCEIRO
-- =====================================================================
CREATE TABLE IF NOT EXISTS categorias_financeiras (
  id_categoria_financeira BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(80) NOT NULL,
  tipo ENUM('entrada','saida') NOT NULL,
  ativo TINYINT(1) NOT NULL DEFAULT 1,
  PRIMARY KEY (id_categoria_financeira),
  UNIQUE KEY uq_categoria_financeira (nome,tipo),
  KEY idx_categoria_financeira_tipo (tipo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT IGNORE INTO categorias_financeiras (nome,tipo,ativo) VALUES
('Servicos automotivos','entrada',1),
('Venda de combos','entrada',1),
('Venda de produtos','entrada',1),
('Outras receitas','entrada',1),
('Produtos e insumos','saida',1),
('Aluguel e estrutura','saida',1),
('Marketing','saida',1),
('Outras despesas','saida',1);

CREATE TABLE IF NOT EXISTS movimentacoes_financeiras (
  id_movimentacao BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_categoria_financeira BIGINT UNSIGNED NOT NULL,
  id_cliente BIGINT UNSIGNED DEFAULT NULL,
  id_agendamento BIGINT UNSIGNED DEFAULT NULL,
  descricao VARCHAR(255) NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  data_movimentacao DATETIME NOT NULL,
  data_competencia DATE NOT NULL,
  status ENUM('prevista','confirmada','cancelada') NOT NULL DEFAULT 'confirmada',
  forma_pagamento ENUM('dinheiro','pix','cartao_credito','cartao_debito','transferencia','outro') DEFAULT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_movimentacao),
  KEY idx_mov_data_status (data_movimentacao,status),
  KEY idx_mov_competencia (data_competencia),
  KEY idx_mov_categoria_data (id_categoria_financeira,data_movimentacao),
  CONSTRAINT fk_mov_categoria FOREIGN KEY (id_categoria_financeira)
    REFERENCES categorias_financeiras(id_categoria_financeira) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_mov_cliente FOREIGN KEY (id_cliente)
    REFERENCES clientes(id_cliente) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_mov_agendamento FOREIGN KEY (id_agendamento)
    REFERENCES agendamentos(id_agendamento) ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 13. CONTATO E CONFIGURACOES PUBLICAS DO SITE
-- O numero de agendamento informado foi registrado aqui.
-- =====================================================================
CREATE TABLE IF NOT EXISTS mensagens_contato (
  id_mensagem BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  nome VARCHAR(120) NOT NULL,
  telefone VARCHAR(20) DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  assunto VARCHAR(150) DEFAULT NULL,
  mensagem TEXT NOT NULL,
  status ENUM('nova','lida','respondida','arquivada') NOT NULL DEFAULT 'nova',
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_mensagem),
  KEY idx_mensagens_status_data (status,criado_em)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS configuracoes_site (
  chave VARCHAR(80) NOT NULL,
  valor TEXT NOT NULL,
  atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (chave)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO configuracoes_site (chave,valor) VALUES
('nome_empresa','POISON Estetica Automotiva'),
('telefone_agendamento','27999291037'),
('whatsapp_agendamento','5527999291037'),
('moeda','BRL')
ON DUPLICATE KEY UPDATE valor=VALUES(valor);

-- =====================================================================
-- 14. VIEWS UTILIZADAS PELO SITE
-- =====================================================================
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
  COALESCE(SUM(ats.valor_cobrado),0.00) AS total_servicos,
  COUNT(DISTINCT ats.id_servico) AS quantidade_servicos
FROM veiculos v
INNER JOIN clientes c ON c.id_cliente=v.id_cliente
INNER JOIN agendamentos a ON a.id_veiculo=v.id_veiculo
LEFT JOIN profissionais p ON p.id_profissional=a.id_profissional
LEFT JOIN combos co ON co.id_combo=a.id_combo
LEFT JOIN agendamento_servicos ats ON ats.id_agendamento=a.id_agendamento
LEFT JOIN servicos s ON s.id_servico=ats.id_servico
GROUP BY
  v.id_veiculo,v.placa,v.marca,v.modelo,v.cor,c.id_cliente,c.nome,
  a.id_agendamento,a.data_hora_inicio,a.data_hora_fim,a.status,a.observacoes,
  p.nome,co.nome;

CREATE OR REPLACE VIEW vw_agendamentos_semana AS
SELECT
  a.id_agendamento,a.data_hora_inicio,a.data_hora_fim,a.status,
  c.nome AS cliente,v.placa,v.marca,v.modelo,p.nome AS profissional,
  GROUP_CONCAT(DISTINCT s.nome ORDER BY s.nome SEPARATOR ', ') AS servicos
FROM agendamentos a
INNER JOIN clientes c ON c.id_cliente=a.id_cliente
INNER JOIN veiculos v ON v.id_veiculo=a.id_veiculo
LEFT JOIN profissionais p ON p.id_profissional=a.id_profissional
LEFT JOIN agendamento_servicos ats ON ats.id_agendamento=a.id_agendamento
LEFT JOIN servicos s ON s.id_servico=ats.id_servico
WHERE YEARWEEK(a.data_hora_inicio,1)=YEARWEEK(CURRENT_DATE,1)
GROUP BY a.id_agendamento,a.data_hora_inicio,a.data_hora_fim,a.status,
  c.nome,v.placa,v.marca,v.modelo,p.nome;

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

-- =====================================================================
-- FIM DO BANCO POISON
-- Para criar o primeiro administrador, use o PHP com password_hash().
-- Nao cadastre senha em texto puro diretamente nesta tabela.
-- =====================================================================
-- POISON API - tabela para tokens temporarios do painel Android
-- Execute depois de importar poison_banco_completo.sql.
USE poison_estetica;

CREATE TABLE IF NOT EXISTS api_tokens (
  id_token BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  id_administrador BIGINT UNSIGNED NOT NULL,
  token_hash CHAR(64) NOT NULL,
  expira_em DATETIME NOT NULL,
  criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id_token),
  UNIQUE KEY uq_api_tokens_hash (token_hash),
  KEY idx_api_tokens_expira (expira_em),
  CONSTRAINT fk_api_token_admin FOREIGN KEY (id_administrador)
    REFERENCES administradores(id_administrador) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
