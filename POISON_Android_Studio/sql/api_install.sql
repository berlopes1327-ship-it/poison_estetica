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
