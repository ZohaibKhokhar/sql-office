CREATE TABLE Providers (
    ProviderId INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    Email NVARCHAR(150) UNIQUE NOT NULL,
    Phone NVARCHAR(20) NULL,
    Specialty NVARCHAR(100) NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedAt DATETIME NOT NULL DEFAULT GETDATE(),
    UpdatedAt DATETIME NULL
);



go

CREATE PROCEDURE sp_AddProvider
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Email NVARCHAR(150),
    @Phone NVARCHAR(20) = NULL,
    @Specialty NVARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Providers (FirstName, LastName, Email, Phone, Specialty)
    VALUES (@FirstName, @LastName, @Email, @Phone, @Specialty);

    SELECT SCOPE_IDENTITY() AS NewProviderId;
END;

go
CREATE PROCEDURE sp_UpdateProvider
    @ProviderId INT,
    @FirstName NVARCHAR(100),
    @LastName NVARCHAR(100),
    @Email NVARCHAR(150),
    @Phone NVARCHAR(20) = NULL,
    @Specialty NVARCHAR(100) = NULL,
    @IsActive BIT = 1
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Providers
    SET FirstName = @FirstName,
        LastName = @LastName,
        Email = @Email,
        Phone = @Phone,
        Specialty = @Specialty,
        IsActive = @IsActive,
        UpdatedAt = GETDATE()
    WHERE ProviderId = @ProviderId;
END;
go

CREATE PROCEDURE sp_DeleteProvider
    @ProviderId INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM Providers WHERE ProviderId = @ProviderId;
END;

go
CREATE PROCEDURE sp_GetProviderById
    @ProviderId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM Providers WHERE ProviderId = @ProviderId;
END;
go

CREATE PROCEDURE sp_GetAllProviders
AS
BEGIN
    SET NOCOUNT ON;

    SELECT * FROM Providers ORDER BY LastName, FirstName;
END;
