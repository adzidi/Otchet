USE SMP;
GO

CREATE TABLE dbo.Patient (
    PatientId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Patient PRIMARY KEY,
    PolicyNumber   NVARCHAR(16)  NOT NULL CONSTRAINT UQ_Patient_Policy UNIQUE,
    LastName       NVARCHAR(100) NOT NULL,
    FirstName      NVARCHAR(100) NOT NULL,
    MiddleName     NVARCHAR(100) NULL,
    BirthDate      DATE          NOT NULL,
    Address        NVARCHAR(300) NOT NULL,
    Phone          NVARCHAR(20)  NULL
);
GO

CREATE TABLE dbo.Brigade (
    BrigadeId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Brigade PRIMARY KEY,
    BrigadeNumber  NVARCHAR(10) NOT NULL CONSTRAINT UQ_Brigade_Number UNIQUE,
    Type           NVARCHAR(20) NOT NULL CONSTRAINT CK_Brigade_Type CHECK (Type IN (N'врачебная', N'фельдшерская')),
    VehicleNumber  NVARCHAR(15) NULL,
    CurrentStatus  NVARCHAR(20) NOT NULL CONSTRAINT DF_Brigade_Status DEFAULT N'свободна'
                   CONSTRAINT CK_Brigade_Status CHECK (CurrentStatus IN (N'свободна', N'на_выезде', N'на_обеде', N'не_работает'))
);
GO

CREATE TABLE dbo.Result (
    ResultId              INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Result PRIMARY KEY,
    Code                  NVARCHAR(10)  NOT NULL CONSTRAINT UQ_Result_Code UNIQUE,
    Name                  NVARCHAR(200) NOT NULL,
    RequiresHospitalization BIT NOT NULL CONSTRAINT DF_Result_Hosp DEFAULT 0
);
GO

CREATE TABLE dbo.Employee (
    EmployeeId      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Employee PRIMARY KEY,
    BrigadeId       INT NULL CONSTRAINT FK_Employee_Brigade REFERENCES dbo.Brigade(BrigadeId),
    FullName        NVARCHAR(200) NOT NULL,
    Position        NVARCHAR(100) NOT NULL,
    Role            NVARCHAR(30)  NOT NULL CONSTRAINT CK_Employee_Role CHECK (Role IN (N'диспетчер', N'врач', N'фельдшер', N'водитель')),
    PersonnelNumber NVARCHAR(20)  NOT NULL CONSTRAINT UQ_Employee_PersNum UNIQUE
);
GO

CREATE TABLE dbo.Dispatcher (
    DispatcherId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Dispatcher PRIMARY KEY,
    EmployeeId   INT NOT NULL CONSTRAINT UQ_Dispatcher_Emp UNIQUE
                 CONSTRAINT FK_Dispatcher_Employee REFERENCES dbo.Employee(EmployeeId)
);
GO

CREATE TABLE dbo.[Call] (
    CallId          INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Call PRIMARY KEY,
    PatientId       INT NOT NULL CONSTRAINT FK_Call_Patient    REFERENCES dbo.Patient(PatientId),
    DispatcherId    INT NOT NULL CONSTRAINT FK_Call_Dispatcher REFERENCES dbo.Dispatcher(DispatcherId),
    BrigadeId       INT NOT NULL CONSTRAINT FK_Call_Brigade    REFERENCES dbo.Brigade(BrigadeId),
    ResultId        INT NULL     CONSTRAINT FK_Call_Result     REFERENCES dbo.Result(ResultId),
    AcceptDatetime  DATETIME2 NOT NULL CONSTRAINT DF_Call_Accept DEFAULT GETDATE(),
    CallAddress     NVARCHAR(300) NOT NULL,
    Reason          NVARCHAR(300) NOT NULL,
    UrgencyCategory NVARCHAR(20) NOT NULL CONSTRAINT CK_Call_Urgency CHECK (UrgencyCategory IN (N'экстренный', N'неотложный')),
    Status          NVARCHAR(20) NOT NULL CONSTRAINT DF_Call_Status DEFAULT N'принят'
                    CONSTRAINT CK_Call_Status CHECK (Status IN (N'принят', N'передан', N'выехал', N'прибыл', N'завершён')),
    DepartureTime   DATETIME2 NULL,
    ArrivalTime     DATETIME2 NULL,
    CompletionTime  DATETIME2 NULL
);
GO

CREATE INDEX IX_Call_AcceptDatetime ON dbo.[Call](AcceptDatetime);
CREATE INDEX IX_Call_Status         ON dbo.[Call](Status);
CREATE INDEX IX_Call_Brigade        ON dbo.[Call](BrigadeId);
CREATE INDEX IX_Employee_Brigade    ON dbo.Employee(BrigadeId);
GO

INSERT INTO dbo.Result (Code, Name, RequiresHospitalization) VALUES
 (N'GOSP',  N'Госпитализирован', 1),
 (N'OTKAZ', N'Отказ от госпитализации', 0),
 (N'POMOM', N'Помощь на месте', 0),
 (N'LETAL', N'Летальный исход', 0);
GO

INSERT INTO dbo.Brigade (BrigadeNumber, Type, VehicleNumber, CurrentStatus) VALUES
 (N'101', N'врачебная',    N'А123ВС02', N'свободна'),
 (N'102', N'фельдшерская', N'А456ЕК02', N'свободна'),
 (N'103', N'фельдшерская', N'А789МН02', N'на_выезде');
GO