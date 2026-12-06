-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: Database-Scoped MAXDOP
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Set database-scoped MAXDOP (SQL Server 2016+)
-- This overrides the instance-level setting for this database only
ALTER DATABASE [ReportingDB] 
SET MAXDOP = 8;

ALTER DATABASE [OLTPDB] 
SET MAXDOP = 2;

-- Verify database-scoped settings
SELECT 
    d.name AS database_name,
    dsc.name AS setting_name,
    dsc.value AS setting_value
FROM sys.databases d
CROSS APPLY sys.database_scoped_configurations dsc
WHERE dsc.name = 'MAXDOP'
AND d.database_id > 4;
