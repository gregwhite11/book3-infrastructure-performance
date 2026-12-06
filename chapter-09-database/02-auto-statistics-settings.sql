-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Auto-Statistics Settings
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Statistics configuration audit across all databases
SELECT 
    d.name AS database_name,
    d.is_auto_create_stats_on AS auto_create,
    d.is_auto_update_stats_on AS auto_update,
    d.is_auto_update_stats_async_on AS async_update,
    d.is_auto_create_stats_incremental_on AS incremental,
    CASE 
        WHEN d.is_auto_create_stats_on = 0 THEN '🔴 Auto-create OFF'
        WHEN d.is_auto_update_stats_on = 0 THEN '🔴 Auto-update OFF'
        WHEN d.is_auto_update_stats_async_on = 0 THEN '🟡 Consider async for OLTP'
        ELSE '🟢 All statistics options properly configured'
    END AS assessment
FROM sys.databases d
WHERE d.database_id > 4
ORDER BY d.name;
