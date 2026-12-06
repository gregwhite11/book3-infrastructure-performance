-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: Configuration Snapshot Table
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Store configuration snapshots for historical comparison
CREATE TABLE dbo.ConfigurationSnapshots (
    SnapshotID      INT IDENTITY(1,1),
    SnapshotDate    DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    ServerName      NVARCHAR(128) NOT NULL DEFAULT @@SERVERNAME,
    SettingName     NVARCHAR(200) NOT NULL,
    ConfiguredValue SQL_VARIANT,
    RunningValue    SQL_VARIANT,
    IsDynamic       BIT,
    PRIMARY KEY (SnapshotID, SettingName)
);
GO

-- Capture a snapshot
INSERT INTO dbo.ConfigurationSnapshots 
    (SettingName, ConfiguredValue, RunningValue, IsDynamic)
SELECT 
    name, value, value_in_use, is_dynamic
FROM sys.configurations;
GO
