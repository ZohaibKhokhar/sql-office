CREATE TABLE Visits (
    VisitId INT PRIMARY KEY IDENTITY(1,1),
    PatientId INT NOT NULL,
    ProviderId INT NOT NULL,
    StartTime DATETIME NOT NULL,
    DurationMinutes INT NOT NULL,
    CreatedAt DATETIME DEFAULT GETDATE(),
    
    FOREIGN KEY (PatientId) REFERENCES Patients(PatientId),
    FOREIGN KEY (ProviderId) REFERENCES Providers(ProviderId)
);

select * from Visits
go
CREATE PROCEDURE sp_AddVisit
    @PatientId INT,
    @ProviderId INT,
    @StartTime DATETIME,
    @DurationMinutes INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate duration
    IF @DurationMinutes NOT IN (15, 30, 60)
    BEGIN
        RAISERROR('Invalid duration. Allowed: 15, 30, 60 minutes.', 16, 1);
        RETURN;
    END

    DECLARE @StartT TIME = CAST(@StartTime AS TIME);
    DECLARE @EndTime DATETIME = DATEADD(MINUTE, @DurationMinutes, @StartTime);
    DECLARE @EndT   TIME = CAST(@EndTime AS TIME);
    DECLARE @BreakStart TIME = '13:00';
    DECLARE @BreakEnd   TIME = '14:00';
    DECLARE @BizStart   TIME = '09:00';
    DECLARE @BizEnd     TIME = '18:00';

    -- Must be same calendar day (no cross-day)
    IF CAST(@StartTime AS DATE) <> CAST(@EndTime AS DATE)
    BEGIN
        RAISERROR('Visit may not span multiple days.', 16, 1);
        RETURN;
    END

    -- Must be fully within business hours
    IF (@StartT < @BizStart) OR (@EndT > @BizEnd)
    BEGIN
        RAISERROR('Visit must be within business hours 09:00–18:00.', 16, 1);
        RETURN;
    END

    -- Must NOT intersect lunch break (13:00–14:00)
    IF (@StartT < @BreakEnd) AND (@EndT > @BreakStart)
    BEGIN
        RAISERROR('Visit may not overlap the 13:00–14:00 break.', 16, 1);
        RETURN;
    END

    -- Conflict-safe insert
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    BEGIN TRAN;

    -- Lock & check overlapping visits for the same provider on the same day
    DECLARE @ConfStart DATETIME, @ConfEnd DATETIME;

    SELECT TOP 1
        @ConfStart = v.StartTime,
        @ConfEnd   = DATEADD(MINUTE, v.DurationMinutes, v.StartTime)
    FROM Visits v WITH (UPDLOCK, HOLDLOCK)
    WHERE v.ProviderId = @ProviderId
      AND CAST(v.StartTime AS DATE) = CAST(@StartTime AS DATE)
      AND @StartTime < DATEADD(MINUTE, v.DurationMinutes, v.StartTime)
      AND @EndTime   > v.StartTime;

    IF (@ConfStart IS NOT NULL)
    BEGIN
        DECLARE @ConfStartStr VARCHAR(19), @ConfEndStr VARCHAR(19);

        SET @ConfStartStr = CONVERT(VARCHAR(19), @ConfStart, 120);
        SET @ConfEndStr   = CONVERT(VARCHAR(19), @ConfEnd, 120);

        ROLLBACK TRAN;
        RAISERROR('Conflict with existing visit from %s to %s.', 16, 1, @ConfStartStr, @ConfEndStr);
        RETURN;
    END

    -- Insert new visit
    INSERT INTO Visits (PatientId, ProviderId, StartTime, DurationMinutes)
    VALUES (@PatientId, @ProviderId, @StartTime, @DurationMinutes);

    DECLARE @NewId INT = SCOPE_IDENTITY();

    COMMIT TRAN;

    SELECT @NewId AS NewVisitId;
END;


go
 --drop procedure sp_GetVisitById
 go

GO
CREATE OR ALTER PROCEDURE sp_UpdateVisit
    @VisitId INT,
    @PatientId INT,
    @ProviderId INT,
    @StartTime DATETIME,
    @DurationMinutes INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate duration
    IF @DurationMinutes NOT IN (15, 30, 60)
    BEGIN
        RAISERROR('Invalid duration. Allowed: 15, 30, 60 minutes.', 16, 1);
        RETURN;
    END

    DECLARE @StartT TIME = CAST(@StartTime AS TIME);
    DECLARE @EndTime DATETIME = DATEADD(MINUTE, @DurationMinutes, @StartTime);
    DECLARE @EndT   TIME = CAST(@EndTime AS TIME);
    DECLARE @BreakStart TIME = '13:00';
    DECLARE @BreakEnd   TIME = '14:00';
    DECLARE @BizStart   TIME = '09:00';
    DECLARE @BizEnd     TIME = '18:00';

    -- Must be same calendar day
    IF CAST(@StartTime AS DATE) <> CAST(@EndTime AS DATE)
    BEGIN
        RAISERROR('Visit may not span multiple days.', 16, 1);
        RETURN;
    END

    -- Business hours check
    IF (@StartT < @BizStart) OR (@EndT > @BizEnd)
    BEGIN
        RAISERROR('Visit must be within business hours 09:00–18:00.', 16, 1);
        RETURN;
    END

    -- Lunch break check
    IF (@StartT < @BreakEnd) AND (@EndT > @BreakStart)
    BEGIN
        RAISERROR('Visit may not overlap the 13:00–14:00 break.', 16, 1);
        RETURN;
    END

    -- Conflict-safe update
    SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
    BEGIN TRAN;

    DECLARE @ConfStart DATETIME, @ConfEnd DATETIME;

    SELECT TOP 1
        @ConfStart = v.StartTime,
        @ConfEnd   = DATEADD(MINUTE, v.DurationMinutes, v.StartTime)
    FROM Visits v WITH (UPDLOCK, HOLDLOCK)
    WHERE v.ProviderId = @ProviderId
      AND v.VisitId <> @VisitId
      AND CAST(v.StartTime AS DATE) = CAST(@StartTime AS DATE)
      AND @StartTime < DATEADD(MINUTE, v.DurationMinutes, v.StartTime)
      AND @EndTime   > v.StartTime;

    IF (@ConfStart IS NOT NULL)
    BEGIN
        DECLARE @ConfStartStr VARCHAR(19), @ConfEndStr VARCHAR(19);

        SET @ConfStartStr = CONVERT(VARCHAR(19), @ConfStart, 120);
        SET @ConfEndStr   = CONVERT(VARCHAR(19), @ConfEnd, 120);

        ROLLBACK TRAN;
        RAISERROR('Conflict with existing visit from %s to %s.', 16, 1, @ConfStartStr, @ConfEndStr);
        RETURN;
    END

    UPDATE Visits
    SET PatientId = @PatientId,
        ProviderId = @ProviderId,
        StartTime = @StartTime,
        DurationMinutes = @DurationMinutes
    WHERE VisitId = @VisitId;

    COMMIT TRAN;
END;
GO



go

CREATE OR ALTER PROCEDURE sp_DeleteVisit
    @VisitId INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Visits WHERE VisitId = @VisitId;
END;


go

CREATE OR ALTER PROCEDURE sp_GetVisitById
    @VisitId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT *
    FROM Visits
    WHERE VisitId = @VisitId;
END;

go

CREATE PROCEDURE sp_GetAllVisits
AS
BEGIN
    SET NOCOUNT ON;

    SELECT v.VisitId, v.StartTime, v.DurationMinutes, v.CreatedAt,
           p.FirstName + ' ' + p.LastName AS PatientName,
           pr.FirstName + ' ' + pr.LastName AS ProviderName
    FROM Visits v
    INNER JOIN Patients p ON v.PatientId = p.PatientId
    INNER JOIN Providers pr ON v.ProviderId = pr.ProviderId
    ORDER BY v.StartTime;
END;

go

CREATE OR ALTER PROCEDURE sp_GetVisitsByProviderAndDate
    @ProviderId INT,
    @Date DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT VisitId, PatientId, ProviderId, StartTime, DurationMinutes, CreatedAt
    FROM Visits
    WHERE ProviderId = @ProviderId
      AND CAST(StartTime AS DATE) = @Date
    ORDER BY StartTime;
END;

go


CREATE PROCEDURE sp_GetVisitsByProviderAndWeek
    @ProviderId INT,
    @WeekStart DATETIME,
    @WeekEnd DATETIME
AS
BEGIN
    SELECT * FROM Visits
    WHERE ProviderId = @ProviderId
      AND StartTime >= @WeekStart
      AND StartTime < DATEADD(DAY, 1, @WeekEnd) 
    ORDER BY StartTime;
END
go


select * from [User]


