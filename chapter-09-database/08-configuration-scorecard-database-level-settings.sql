-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Configuration Scorecard: Database-Level Settings
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 9

-- Check: Compatibility level currency
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Database', 'Compatibility Level Currency',
    CAST(MIN(compatibility_level) AS NVARCHAR(10)) + ' (lowest across ' + CAST(COUNT(*) AS NVARCHAR(10)) + ' databases)',
    'Match server version',
    CASE WHEN MIN(compatibility_level) < 130 THEN 'R'
         WHEN MIN(compatibility_level) < (SELECT CASE CAST(SERVERPROPERTY('ProductMajorVersion') AS INT)
                WHEN 13 THEN 130 WHEN 14 THEN 140 WHEN 15 THEN 150 WHEN 16 THEN 160 ELSE 130 END)
         THEN 'Y'
         ELSE 'G' END,
    CASE WHEN MIN(compatibility_level) < 130 
        THEN 'Database(s) running pre-2016 compatibility level. Missing significant optimizer improvements.'
        ELSE 'Compatibility levels are reasonably current.' END,
    'Ch09'
FROM sys.databases WHERE database_id > 4;

-- Check: Auto-stats disabled anywhere?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Database', 'Auto Statistics',
    CAST(SUM(CASE WHEN is_auto_create_stats_on = 0 OR is_auto_update_stats_on = 0 THEN 1 ELSE 0 END) AS NVARCHAR(10)) 
        + ' databases with auto-stats disabled',
    '0 databases',
    CASE WHEN SUM(CASE WHEN is_auto_create_stats_on = 0 OR is_auto_update_stats_on = 0 THEN 1 ELSE 0 END) > 0 
        THEN 'R' ELSE 'G' END,
    CASE WHEN SUM(CASE WHEN is_auto_create_stats_on = 0 OR is_auto_update_stats_on = 0 THEN 1 ELSE 0 END) > 0
        THEN 'One or more databases have auto-statistics disabled. Optimizer using stale data.'
        ELSE 'All databases have auto-statistics enabled.' END,
    'Ch09'
FROM sys.databases WHERE database_id > 4;

-- Check: Query Store enabled on user databases
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Database', 'Query Store Coverage',
    CAST(SUM(CASE WHEN is_query_store_on = 1 THEN 1 ELSE 0 END) AS NVARCHAR(10)) + ' of ' 
        + CAST(COUNT(*) AS NVARCHAR(10)) + ' databases',
    'All user databases',
    CASE WHEN SUM(CASE WHEN is_query_store_on = 0 THEN 1 ELSE 0 END) > 0 THEN 'Y' ELSE 'G' END,
    CASE WHEN SUM(CASE WHEN is_query_store_on = 0 THEN 1 ELSE 0 END) > 0
        THEN 'Some databases lack Query Store. No regression detection or plan history.'
        ELSE 'Query Store enabled on all user databases.' END,
    'Ch09'
FROM sys.databases WHERE database_id > 4;
