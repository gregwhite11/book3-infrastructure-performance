-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 19: Security Configuration and Its Performance Impact
-- Section: Row-Level Security and Dynamic Data Masking
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Identify tables with RLS policies and estimate overhead
SELECT 
    OBJECT_SCHEMA_NAME(sp.target_object_id) + '.' + OBJECT_NAME(sp.target_object_id) AS protected_table,
    sp.name AS policy_name,
    sp.is_enabled,
    -- Check predicate complexity
    OBJECT_NAME(sp2.security_predicate_id) AS predicate_function,
    sp2.predicate_type_desc,
    (SELECT SUM(row_count) FROM sys.dm_db_partition_stats 
     WHERE object_id = sp.target_object_id AND index_id <= 1) AS table_row_count,
    '📌 RLS adds per-row predicate evaluation overhead' AS note
FROM sys.security_policies sp
JOIN sys.security_predicates sp2 ON sp.object_id = sp2.object_id
WHERE sp.is_enabled = 1;
