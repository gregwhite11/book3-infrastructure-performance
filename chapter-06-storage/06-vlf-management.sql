-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: VLF Management
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- VLF count analysis across all databases
-- Target: under 200 VLFs per database. Over 1000 is a problem.
DECLARE @VLFResults TABLE (
    DatabaseName NVARCHAR(128), VLFCount INT, 
    LogSizeMB DECIMAL(10,2), Assessment NVARCHAR(100));

DECLARE @dbname NVARCHAR(128);
DECLARE db_cursor CURSOR FAST_FORWARD FOR
    SELECT name FROM sys.databases 
    WHERE state_desc = 'ONLINE' AND database_id > 0;

OPEN db_cursor;
FETCH NEXT FROM db_cursor INTO @dbname;

WHILE @@FETCH_STATUS = 0
BEGIN
    DECLARE @vlf_count INT;
    DECLARE @sql NVARCHAR(500) = N'
        SELECT @cnt = COUNT(*) 
        FROM sys.dm_db_log_info(' + CAST(DB_ID(@dbname) AS NVARCHAR(10)) + ')';
    
    BEGIN TRY
        EXEC sp_executesql @sql, N'@cnt INT OUTPUT', @cnt = @vlf_count OUTPUT;
        
        INSERT INTO @VLFResults
        SELECT @dbname, @vlf_count,
            (SELECT SUM(size * 8.0 / 1024) FROM sys.master_files 
             WHERE database_id = DB_ID(@dbname) AND type = 1),
            CASE 
                WHEN @vlf_count > 1000 THEN '🔴 Excessive VLFs — rebuild log file'
                WHEN @vlf_count > 200 THEN '🟡 Elevated VLFs — consider consolidation'
                ELSE '🟢 Healthy'
            END;
    END TRY
    BEGIN CATCH
        -- Skip databases we can't access
        NULL;
    END CATCH
    
    FETCH NEXT FROM db_cursor INTO @dbname;
END

CLOSE db_cursor;
DEALLOCATE db_cursor;

SELECT * FROM @VLFResults ORDER BY VLFCount DESC;
