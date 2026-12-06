-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Statistics Health Check
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Stale statistics detection (run in each database)
SELECT TOP 20
    OBJECT_SCHEMA_NAME(s.object_id) + '.' + OBJECT_NAME(s.object_id) AS table_name,
    s.name AS stats_name,
    sp.last_updated,
    sp.rows,
    sp.rows_sampled,
    sp.modification_counter AS rows_modified_since_update,
    CASE 
        WHEN sp.modification_counter > sp.rows * 0.20 
        THEN '🔴 >20% modified — likely stale'
        WHEN sp.modification_counter > sp.rows * 0.10 
        THEN '🟡 >10% modified — approaching stale'
        ELSE '🟢 Current'
    END AS freshness
FROM sys.stats s
CROSS APPLY sys.dm_db_stats_properties(s.object_id, s.stats_id) sp
WHERE sp.rows > 1000  -- Focus on tables with meaningful row counts
  AND OBJECTPROPERTY(s.object_id, 'IsUserTable') = 1
ORDER BY sp.modification_counter DESC;
