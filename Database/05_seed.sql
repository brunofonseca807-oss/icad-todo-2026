-- ============================================================
-- 05_seed.sql
-- Dados iniciais: usuário admin + tarefas de exemplo
--
-- Senha do admin: Admin@ICAD!
-- Hash gerado com BCrypt.Net-Next, workFactor 12
-- ============================================================

USE TodoAppDb;
GO

-- ------------------------------------------------------------
-- Usuário admin
-- ------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Username = 'admin')
BEGIN
    INSERT INTO dbo.Users (Username, PasswordHash, Email)
    VALUES (
        'admin',
        '$2a$12$J4dVSG5HAMM4YI7O5lhhE.WXD6.0A62nCO3Tg4CLltxlVIZ0cJVo.',
        'admin@icad.com.br'
    );

    PRINT 'Usuário admin inserido.';
END
ELSE
    PRINT 'Usuário admin já existe.';
GO

-- ------------------------------------------------------------
-- Tarefas de exemplo
-- ------------------------------------------------------------
DECLARE @AdminId INT = (SELECT Id FROM dbo.Users WHERE Username = 'admin');

IF NOT EXISTS (SELECT 1 FROM dbo.Tasks WHERE UserId = @AdminId)
BEGIN
    INSERT INTO dbo.Tasks (Title, Description, DueDate, Difficulty, IsCompleted, UserId)
    VALUES
        (
            'Configurar ambiente de desenvolvimento',
            'Instalar .NET 8 SDK, SQL Server e VS Code com as extensões necessárias.',
            DATEADD(DAY, 3, CAST(GETDATE() AS DATE)),
            1,   -- Fácil
            1,   -- Concluída
            @AdminId
        ),
        (
            'Modelar banco de dados',
            'Definir entidades, relacionamentos e criar os scripts SQL do projeto.',
            DATEADD(DAY, 5, CAST(GETDATE() AS DATE)),
            2,   -- Médio
            1,   -- Concluída
            @AdminId
        ),
        (
            'Implementar autenticação JWT',
            'Criar endpoints de login e registro com geração e validação de tokens JWT.',
            DATEADD(DAY, 10, CAST(GETDATE() AS DATE)),
            3,   -- Difícil
            0,   -- Pendente
            @AdminId
        ),
        (
            'Criar interface Blazor',
            'Desenvolver as páginas de listagem, criação e edição de tarefas no frontend.',
            DATEADD(DAY, 15, CAST(GETDATE() AS DATE)),
            2,   -- Médio
            0,   -- Pendente
            @AdminId
        );

    PRINT 'Tarefas de exemplo inseridas.';
END
ELSE
    PRINT 'Tarefas já existem para o usuário admin.';
GO
