-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 14: Proactive Performance Management
-- Section: Maintenance Window Optimization
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Intelligent index maintenance decision matrix
-- Rebuild only what needs rebuilding, reorganize what needs organizing, skip the rest
SELECT 
    OBJECT_SCHEMA_NAME(ips.object_id) + '.' + OBJECT_NAME(ips.object_id) AS table_name,
    i.name AS index_name,
    ips.avg_fragmentation_in_percent AS frag_pct,
    ips.page_count,
    CASE 
        WHEN ips.page_count < 1000 THEN 'SKIP — too small to matter'
        WHEN ips.avg_fragmentation_in_percent < 5 THEN 'SKIP — healthy'
        WHEN ips.avg_fragmentation_in_percent < 30 THEN 'REORGANIZE'
        ELSE 'REBUILD (ONLINE if Enterprise)'
    END AS action,
    -- Estimate maintenance time based on page count
    CASE 
        WHEN ips.page_count < 1000 THEN '< 1 sec'
        WHEN ips.page_count < 100000 THEN '< 30 sec'
        WHEN ips.page_count < 1000000 THEN '1-5 min'
        ELSE '5+ min (schedule carefully)'
    END AS estimated_time
FROM sys.dm_db_index_physical_stats(DB_ID(), NULL, NULL, NULL, 'LIMITED') ips
JOIN sys.indexes i ON ips.object_id = i.object_id AND ips.index_id = i.index_id
WHERE ips.index_id > 0
  AND ips.page_count > 100  -- Skip tiny indexes
ORDER BY 
    CASE WHEN ips.avg_fragmentation_in_percent >= 30 THEN 0 ELSE 1 END,
    ips.page_count DESC;
