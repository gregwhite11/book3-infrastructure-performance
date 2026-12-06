-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 18: SQL Server 2016 Through 2022 — Version-Specific Configuration
-- Section: SQL Server 2022 Configuration Checklist
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- SQL Server 2022 feature enablement verification
SELECT 
    'Parameter Sensitive Plan' AS feature,
    CASE WHEN (SELECT compatibility_level FROM sys.databases WHERE name = DB_NAME()) >= 160
         THEN '🟢 Active (compat 160)' ELSE '🟡 Requires compat level 160' END AS status
UNION ALL
SELECT 'Query Store Hints',
    CASE WHEN (SELECT is_query_store_on FROM sys.databases WHERE name = DB_NAME()) = 1
         THEN '🟢 Available' ELSE '🟡 Requires Query Store' END
UNION ALL
SELECT 'Accelerated Database Recovery',
    CASE WHEN (SELECT is_accelerated_database_recovery_on FROM sys.databases WHERE name = DB_NAME()) = 1
         THEN '🟢 Enabled' ELSE '📌 Not enabled' END
UNION ALL
SELECT 'Memory-Optimized TempDB',
    CASE WHEN SERVERPROPERTY('IsTempdbMetadataMemoryOptimized') = 1
         THEN '🟢 Enabled' ELSE '📌 Not enabled' END;
