-- ============================================================
-- 04_create_stored_procedures.sql
-- SPs: sp_InsertTask e sp_UpdateTask
-- ============================================================

USE TodoAppDb;
GO

-- ------------------------------------------------------------
-- SP: sp_InsertTask
-- Insere uma nova tarefa para um usuário existente.
--
-- Parâmetros:
--   @Title       — título da tarefa (obrigatório)
--   @Description — descrição longa (opcional)
--   @DueDate     — prazo (opcional)
--   @Difficulty  — 1 = Fácil, 2 = Médio, 3 = Difícil (padrão 1)
--   @UserId      — FK para Users.Id (obrigatório)
--
-- Retorna:
--   @NewId (OUTPUT) — Id gerado para a tarefa inserida
-- ------------------------------------------------------------
IF OBJECT_ID('dbo.sp_InsertTask', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_InsertTask;
GO

CREATE PROCEDURE dbo.sp_InsertTask
    @Title       NVARCHAR(200),
    @Description NVARCHAR(MAX) = NULL,
    @DueDate     DATE          = NULL,
    @Difficulty  TINYINT       = 1,
    @UserId      INT,
    @NewId       INT           OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Id = @UserId)
    BEGIN
        RAISERROR('Usuário com Id %d não encontrado.', 16, 1, @UserId);
        RETURN;
    END

    IF @Difficulty NOT BETWEEN 1 AND 3
    BEGIN
        RAISERROR('Difficulty deve ser 1 (Fácil), 2 (Médio) ou 3 (Difícil).', 16, 1);
        RETURN;
    END

    INSERT INTO dbo.Tasks (Title, Description, DueDate, Difficulty, IsCompleted, UserId)
    VALUES (@Title, @Description, @DueDate, @Difficulty, 0, @UserId);

    SET @NewId = SCOPE_IDENTITY();
END;
GO

PRINT 'SP sp_InsertTask criada.';
GO

-- ------------------------------------------------------------
-- SP: sp_UpdateTask
-- Atualiza os campos de uma tarefa existente.
--
-- Parâmetros:
--   @Id          — Id da tarefa a atualizar (obrigatório)
--   @Title       — novo título
--   @Description — nova descrição (NULL mantém o valor atual)
--   @DueDate     — novo prazo (NULL mantém o valor atual)
--   @Difficulty  — novo nível (NULL mantém o valor atual)
--   @IsCompleted — 0 = pendente, 1 = concluída
-- ------------------------------------------------------------
IF OBJECT_ID('dbo.sp_UpdateTask', 'P') IS NOT NULL
    DROP PROCEDURE dbo.sp_UpdateTask;
GO

CREATE PROCEDURE dbo.sp_UpdateTask
    @Id          INT,
    @Title       NVARCHAR(200) = NULL,
    @Description NVARCHAR(MAX) = NULL,
    @DueDate     DATE          = NULL,
    @Difficulty  TINYINT       = NULL,
    @IsCompleted BIT           = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Tasks WHERE Id = @Id)
    BEGIN
        RAISERROR('Tarefa com Id %d não encontrada.', 16, 1, @Id);
        RETURN;
    END

    IF @Difficulty IS NOT NULL AND @Difficulty NOT BETWEEN 1 AND 3
    BEGIN
        RAISERROR('Difficulty deve ser 1 (Fácil), 2 (Médio) ou 3 (Difícil).', 16, 1);
        RETURN;
    END

    UPDATE dbo.Tasks
    SET
        Title       = ISNULL(@Title,       Title),
        Description = ISNULL(@Description, Description),
        DueDate     = ISNULL(@DueDate,     DueDate),
        Difficulty  = ISNULL(@Difficulty,  Difficulty),
        IsCompleted = ISNULL(@IsCompleted, IsCompleted)
    WHERE Id = @Id;
END;
GO

PRINT 'SP sp_UpdateTask criada.';
GO
