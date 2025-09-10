CREATE TABLE AuditLogs (
    AuditLogId INT IDENTITY(1,1) PRIMARY KEY,
    UserId INT NOT NULL,
    [Action] NVARCHAR(200) NOT NULL,
    Info NVARCHAR(MAX) NULL,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE()
);
go

select * from AuditLogs

go

CREATE PROCEDURE sp_AddAuditLog
    @UserId INT,
    @Action NVARCHAR(200),
    @Info NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO AuditLogs (UserId, Action, Info, CreatedAt)
    VALUES (@UserId, @Action, @Info, GETDATE());
END
GO




CREATE PROCEDURE GetAuditLogs
AS
BEGIN
    SET NOCOUNT ON;

    SELECT AuditLogId,
           UserId,
           Action,
           Info,
           CreatedAt
    FROM AuditLogs
    ORDER BY CreatedAt DESC;
END
GO


CREATE PROCEDURE GetAuditLogsByUser
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT AuditLogId,
           UserId,
           Action,
           Info,
           CreatedAt
    FROM AuditLogs
    WHERE UserId = @UserId
    ORDER BY CreatedAt DESC;
END
GO

