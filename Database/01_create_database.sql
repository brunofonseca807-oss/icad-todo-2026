-- ============================================================
-- 01_create_database.sql
-- Cria o banco de dados TodoAppDb
-- ============================================================

USE master;
GO

IF NOT EXISTS (
    SELECT name FROM sys.databases WHERE name = N'TodoAppDb'
)
BEGIN
    CREATE DATABASE TodoAppDb
        COLLATE Latin1_General_CI_AI;

    PRINT 'Banco de dados TodoAppDb criado com sucesso.';
END
ELSE
BEGIN
    PRINT 'Banco de dados TodoAppDb já existe. Nenhuma ação realizada.';
END
GO
