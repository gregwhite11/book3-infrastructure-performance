-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: File Count Recommendations
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Audit your current TempDB configuration
SELECT 
    f.file_id,
    f.name AS logical_name,
    f.physical_name,
    f.size * 8 / 1024 AS size_mb,
    f.growth,
    CASE f.is_percent_growth
        WHEN 1 THEN CAST(f.growth AS VARCHAR) + '% growth'
        ELSE CAST(f.growth * 8 / 1024 AS VARCHAR) + ' MB growth'
    END AS growth_setting,
    f.type_desc
FROM tempdb.sys.database_files f
ORDER BY f.type, f.file_id;

-- Check for uneven sizing (a common problem)
SELECT 
    COUNT(*) AS data_file_count,
    MIN(size * 8 / 1024) AS smallest_file_mb,
    MAX(size * 8 / 1024) AS largest_file_mb,
    CASE 
        WHEN MIN(size) != MAX(size) 
        THEN '🔴 UNEVEN: Files are different sizes. Proportional fill is imbalanced.'
        ELSE '🟢 All files are equal size.'
    END AS sizing_assessment,
    CASE 
        WHEN COUNT(*) = 1 THEN '🔴 Single file — allocation contention likely on busy servers'
        WHEN COUNT(*) < (SELECT cpu_count FROM sys.dm_os_sys_info WHERE cpu_count <= 8)
        THEN '🟡 Fewer files than logical processors'
        ELSE '🟢 File count appropriate'
    END AS count_assessment
FROM tempdb.sys.database_files
WHERE type = 0;  -- Data files only
