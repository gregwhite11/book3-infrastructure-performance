-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: Auto-Growth Settings
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Detect auto-growth events from the default trace
-- These are your "unplanned growth" incidents
SELECT TOP 50
    te.name AS event_name,
    DB_NAME(t.DatabaseID) AS database_name,
    t.FileName AS file_name,
    t.StartTime,
    t.Duration / 1000 AS duration_ms,
    t.IntegerData * 8 / 1024 AS growth_mb,
    CASE 
        WHEN t.Duration / 1000 > 5000 THEN '🔴 Growth took > 5 seconds'
        WHEN t.Duration / 1000 > 1000 THEN '🟡 Growth took > 1 second'
        ELSE '🟢 Quick growth'
    END AS impact
FROM sys.fn_trace_gettable(
    (SELECT REVERSE(SUBSTRING(REVERSE(path), 
            CHARINDEX('\', REVERSE(path)), 260)) + 'log.trc'
     FROM sys.traces WHERE is_default = 1), DEFAULT) t
JOIN sys.trace_events te ON t.EventClass = te.trace_event_id
WHERE te.name IN ('Data File Auto Grow', 'Log File Auto Grow')
ORDER BY t.StartTime DESC;
