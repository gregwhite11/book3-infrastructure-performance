-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 11: Performance Counters and DMV Diagnostics
-- Section: Index Diagnostics
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Unused indexes costing write performance
-- These indexes consume resources on every INSERT/UPDATE/DELETE but help zero reads
SELECT 
    OBJECT_SCHEMA_NAME(i.object_id) + '.' + OBJECT_NAME(i.object_id) AS table_name,
    i.name AS index_name,
    i.type_desc,
    us.user_seeks + us.user_scans + us.user_lookups AS total_reads,
    us.user_updates AS total_writes,
    CAST((SELECT SUM(ps.used_page_count) * 8.0 / 1024 
          FROM sys.dm_db_partition_stats ps 
          WHERE ps.object_id = i.object_id AND ps.index_id = i.index_id) AS DECIMAL(10,1)) AS size_mb,
    'Consider dropping' AS recommendation
FROM sys.indexes i
JOIN sys.dm_db_index_usage_stats us 
    ON i.object_id = us.object_id AND i.index_id = us.index_id
WHERE us.database_id = DB_ID()
  AND i.type_desc != 'HEAP'
  AND i.is_primary_key = 0
  AND i.is_unique_constraint = 0
  AND us.user_seeks + us.user_scans + us.user_lookups = 0  -- Zero reads
  AND us.user_updates > 100  -- But measurable writes
ORDER BY us.user_updates DESC;
