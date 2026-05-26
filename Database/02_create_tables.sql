-- ============================================================
-- 02_create_tables.sql
-- Cria as tabelas Users e Tasks no banco TodoAppDb
-- ============================================================

USE TodoAppDb;
GO

-- ------------------------------------------------------------
-- Tabela: Users
-- ------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'Users' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE dbo.Users (
        Id           INT            NOT NULL IDENTITY(1,1),
        Username     NVARCHAR(100)  NOT NULL,
        PasswordHash NVARCHAR(255)  NOT NULL,
        Email        NVARCHAR(255)  NOT NULL,

        CONSTRAINT PK_Users        PRIMARY KEY (Id),
        CONSTRAINT UQ_Users_Username UNIQUE (Username),
        CONSTRAINT UQ_Users_Email    UNIQUE (Email)
    );

    PRINT 'Tabela Users criada.';
END
ELSE
    PRINT 'Tabela Users já existe.';
GO

-- ------------------------------------------------------------
-- Tabela: Tasks
-- ------------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM sys.tables WHERE name = 'Tasks' AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE dbo.Tasks (
        Id          INT            NOT NULL IDENTITY(1,1),
        Title       NVARCHAR(200)  NOT NULL,
        Description NVARCHAR(MAX)  NULL,
        DueDate     DATE           NULL,
        -- Difficulty: 1 = Fácil | 2 = Médio | 3 = Difícil
        Difficulty  TINYINT        NOT NULL DEFAULT 1,
        IsCompleted BIT            NOT NULL DEFAULT 0,
        UserId      INT            NOT NULL,

        CONSTRAINT PK_Tasks            PRIMARY KEY (Id),
        CONSTRAINT FK_Tasks_Users      FOREIGN KEY (UserId) REFERENCES dbo.Users (Id)
            ON DELETE CASCADE
            ON UPDATE CASCADE,
        CONSTRAINT CK_Tasks_Difficulty CHECK (Difficulty BETWEEN 1 AND 3)
    );

    PRINT 'Tabela Tasks criada.';
END
ELSE
    PRINT 'Tabela Tasks já existe.';
GO
