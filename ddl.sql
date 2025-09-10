--DDL
--user Zohaib_CareLite


create table UserRole(
RoleID int primary key identity(1,1),
RoleName varchar(50) not null unique,
);
create table [User](
UserID int primary key identity(1,1),
RoleID int not null foreign key references UserRole(RoleID),
UserName varchar(200) not null unique,
UserEmail varchar(300) not null,
UserPhoneNumber varchar(13) not null,
UserAddress varchar(200) not null,
UserPassword varchar(200) not null
);

CREATE TABLE Patients (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    PatientName NVARCHAR(150) NOT NULL,
    PatientAddress NVARCHAR(255) NOT NULL,
    DateOfBirth DATE NULL,
    Gender NVARCHAR(20) NULL,
    PhoneNumber NVARCHAR(20) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    CreatedAt DATETIME DEFAULT GETDATE()
);



select * from [User]

