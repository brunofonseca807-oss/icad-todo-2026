-- ============================================================
-- 03_create_view.sql
-- View: vw_TasksWithUser — tarefas com o username do responsável
-- ============================================================

USE TodoAppDb;
GO

IF OBJECT_ID('dbo.vw_TasksWithUser', 'V') IS NOT NULL
    DROP VIEW dbo.vw_TasksWithUser;
GO

CREATE VIEW dbo.vw_TasksWithUser
AS
    SELECT
        t.Id,
        t.Title,
        t.Description,
        t.DueDate,
        CASE t.Difficulty
            WHEN 1 THEN 'Fácil'
            WHEN 2 THEN 'Médio'
            WHEN 3 THEN 'Difícil'
        END                     AS Difficulty,
        t.IsCompleted,
        u.Id                    AS UserId,
        u.Username,
        u.Email
    FROM  dbo.Tasks t
    INNER JOIN dbo.Users u ON u.Id = t.UserId;
GO

PRINT 'View vw_TasksWithUser criada com sucesso.';
GO
