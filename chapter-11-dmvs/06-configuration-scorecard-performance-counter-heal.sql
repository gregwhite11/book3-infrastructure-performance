-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 11: Performance Counters and DMV Diagnostics
-- Section: Configuration Scorecard: Performance Counter Health
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 11

-- Check: Compilation ratio
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Performance', 'Compilation Ratio',
    CAST(CAST(100.0 * comp.cntr_value / NULLIF(batch.cntr_value, 0) AS DECIMAL(5,1)) AS NVARCHAR(20)) + '%',
    'Under 10%',
    CASE WHEN 100.0 * comp.cntr_value / NULLIF(batch.cntr_value, 0) > 25 THEN 'R'
         WHEN 100.0 * comp.cntr_value / NULLIF(batch.cntr_value, 0) > 10 THEN 'Y'
         ELSE 'G' END,
    'Compilations as % of batch requests. High ratios indicate plan cache inefficiency.',
    'Ch11'
FROM (SELECT cntr_value FROM sys.dm_os_performance_counters WHERE counter_name = 'SQL Compilations/sec') comp
CROSS JOIN (SELECT cntr_value FROM sys.dm_os_performance_counters WHERE counter_name = 'Batch Requests/sec') batch;

-- Check: Full Scans rate
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Performance', 'Full Scans/sec vs Index Searches/sec',
    CAST(CAST(100.0 * scans.cntr_value / NULLIF(scans.cntr_value + seeks.cntr_value, 0) AS DECIMAL(5,1)) AS NVARCHAR(20)) + '% scans',
    'Under 20% for OLTP',
    CASE WHEN 100.0 * scans.cntr_value / NULLIF(scans.cntr_value + seeks.cntr_value, 0) > 40 THEN 'R'
         WHEN 100.0 * scans.cntr_value / NULLIF(scans.cntr_value + seeks.cntr_value, 0) > 20 THEN 'Y'
         ELSE 'G' END,
    'High full scan ratio indicates missing indexes or table scan-heavy queries.',
    'Ch11'
FROM (SELECT cntr_value FROM sys.dm_os_performance_counters WHERE counter_name = 'Full Scans/sec') scans
CROSS JOIN (SELECT cntr_value FROM sys.dm_os_performance_counters WHERE counter_name = 'Index Searches/sec') seeks;
