use Zohaib_CareLite

go
CREATE PROCEDURE SP_Patient_Create
    @PatientName NVARCHAR(150),
    @PatientAddress NVARCHAR(255) = NULL,
    @DateOfBirth DATE = NULL,
    @Gender NVARCHAR(20) = NULL,
    @PhoneNumber NVARCHAR(20) = NULL,
    @Email NVARCHAR(150) = NULL
AS
BEGIN
    INSERT INTO Patients (PatientName, PatientAddress, DateOfBirth, Gender, PhoneNumber, Email)
    VALUES (@PatientName, @PatientAddress, @DateOfBirth, @Gender, @PhoneNumber, @Email);

    SELECT SCOPE_IDENTITY() AS NewPatientID;
END
GO
CREATE PROCEDURE sp_Patient_Create
    @PatientName NVARCHAR(150),
    @PatientAddress NVARCHAR(255),
    @DateOfBirth DATE = NULL,
    @Gender NVARCHAR(20) = NULL,
    @PhoneNumber NVARCHAR(20),
    @Email NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

  
    IF EXISTS (SELECT 1 FROM Patients WHERE Email = @Email)
    BEGIN
        RAISERROR('Email already exists', 16, 1);
        RETURN -1;
    END

   
    IF EXISTS (SELECT 1 FROM Patients WHERE PatientName = @PatientName AND PhoneNumber = @PhoneNumber)
    BEGIN
        RAISERROR('Patient with same name and phone number already exists', 16, 1);
        RETURN -2;
    END

    INSERT INTO Patients (PatientName, PatientAddress, DateOfBirth, Gender, PhoneNumber, Email)
    VALUES (@PatientName, @PatientAddress, @DateOfBirth, @Gender, @PhoneNumber, @Email);

    SELECT SCOPE_IDENTITY(); -- Return the new PatientID
END





go


go

CREATE PROCEDURE SP_Patient_GetById
    @PatientID INT
AS
BEGIN
    SELECT PatientID, PatientName, PatientAddress, DateOfBirth, Gender, PhoneNumber, Email, CreatedAt
    FROM Patients
    WHERE PatientID = @PatientID;
END;


go



CREATE PROCEDURE SP_Patient_GetAll
AS
BEGIN
    SELECT PatientID, PatientName, PatientAddress, DateOfBirth, Gender, PhoneNumber, Email, CreatedAt
    FROM Patients
    ORDER BY PatientID DESC;
END;


go
CREATE PROCEDURE SP_Patient_Update
    @PatientID INT,
    @PatientName NVARCHAR(150),
    @PatientAddress NVARCHAR(255) = NULL,
    @DateOfBirth DATE = NULL,
    @Gender NVARCHAR(20) = NULL,
    @PhoneNumber NVARCHAR(20) = NULL,
    @Email NVARCHAR(150) = NULL
AS
BEGIN
    UPDATE Patients
    SET 
        PatientName = @PatientName,
        PatientAddress = @PatientAddress,
        DateOfBirth = @DateOfBirth,
        Gender = @Gender,
        PhoneNumber = @PhoneNumber,
        Email = @Email
    WHERE PatientID = @PatientID;

    SELECT @@ROWCOUNT AS RowsAffected;
END
GO
CREATE PROCEDURE SP_Patient_Delete
    @PatientID INT
AS
BEGIN
    DELETE FROM Patients
    WHERE PatientID = @PatientID;
END;

go

--DROP PROCEDURE IF EXISTS SP_Patient_Delete;
CREATE PROCEDURE SP_Patient_Search
    @SearchTerm NVARCHAR(100) = NULL,
    @Page INT = 1,
    @PageSize INT = 10,
    @SortBy NVARCHAR(50) = 'PatientName', -- Can be: PatientName, CreatedAt
    @SortOrder NVARCHAR(4) = 'ASC'        -- ASC or DESC
AS
BEGIN
    SET NOCOUNT ON;

    -- Normalize search term
    DECLARE @NormalizedSearch NVARCHAR(100) = LOWER(ISNULL(@SearchTerm, ''));
    DECLARE @Offset INT = (@Page - 1) * @PageSize;

    DECLARE @SQL NVARCHAR(MAX) = N'
        WITH PatientResult AS (
            SELECT 
                PatientID,
                PatientName,
                PatientAddress,
                DateOfBirth,
                Gender,
                PhoneNumber,
                Email,
                CreatedAt
            FROM Patients
            WHERE
                (@NormalizedSearch = ''''
                 OR LOWER(PatientName) LIKE ''%'' + @NormalizedSearch + ''%''
                 OR LOWER(Email) LIKE ''%'' + @NormalizedSearch + ''%''
                 OR LOWER(PatientAddress) LIKE ''%'' + @NormalizedSearch + ''%'')
        )
        SELECT *
        FROM PatientResult
        ORDER BY ' + QUOTENAME(@SortBy) + ' ' + @SortOrder + '
        OFFSET (@Offset) ROWS
        FETCH NEXT @PageSize ROWS ONLY;

        SELECT COUNT(*)
        FROM Patients
        WHERE
            (@NormalizedSearch = ''''
             OR LOWER(PatientName) LIKE ''%'' + @NormalizedSearch + ''%''
             OR LOWER(Email) LIKE ''%'' + @NormalizedSearch + ''%''
             OR LOWER(PatientAddress) LIKE ''%'' + @NormalizedSearch + ''%'');
    ';

    EXEC sp_executesql @SQL,
        N'@NormalizedSearch NVARCHAR(100), @Offset INT, @PageSize INT',
        @NormalizedSearch = @NormalizedSearch,
        @Offset = @Offset,
        @PageSize = @PageSize;
END
GO