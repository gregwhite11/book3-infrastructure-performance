-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: Storage Tables
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Baseline collection tables
-- Create in a dedicated DBA utility database (not master, not user databases)

CREATE TABLE dbo.BaselineMetrics (
    CaptureID       BIGINT IDENTITY(1,1) PRIMARY KEY,
    CaptureTime     DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    BatchRequestsSec    BIGINT,
    CompilationsSec     BIGINT,
    ReCompilationsSec   BIGINT,
    UserConnections     INT,
    SQLServerCPUPct     INT,
    TotalCPUPct         INT,
    AvailableMemoryMB   BIGINT,
    PageLifeExpectancy  BIGINT,
    MemoryGrantsPending INT,
    TargetServerMemoryMB BIGINT,
    TotalServerMemoryMB  BIGINT,
    PendingIORequests   INT
);

CREATE TABLE dbo.BaselineWaitStats (
    CaptureID       BIGINT IDENTITY(1,1),
    CaptureTime     DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    WaitType        NVARCHAR(120) NOT NULL,
    WaitingTasks    BIGINT,
    WaitTimeMs      BIGINT,
    SignalWaitTimeMs BIGINT,
    PRIMARY KEY (CaptureID, WaitType)
);

CREATE TABLE dbo.BaselineIOStats (
    CaptureID       BIGINT IDENTITY(1,1),
    CaptureTime     DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    DatabaseName    NVARCHAR(128),
    FileType        NVARCHAR(10),   -- DATA or LOG
    ReadLatencyMs   DECIMAL(10,2),
    WriteLatencyMs  DECIMAL(10,2),
    IOStallReadMs   BIGINT,
    IOStallWriteMs  BIGINT,
    NumReads        BIGINT,
    NumWrites       BIGINT,
    PRIMARY KEY (CaptureID, DatabaseName, FileType)
);

CREATE TABLE dbo.BaselineConfiguration (
    CaptureID       BIGINT IDENTITY(1,1),
    CaptureTime     DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    SettingName     NVARCHAR(200),
    ConfigValue     SQL_VARIANT,
    RunValue        SQL_VARIANT,
    PRIMARY KEY (CaptureID, SettingName)
);
