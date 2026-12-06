-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: The Compatibility Level Time Bomb
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Find databases running at suboptimal compatibility levels
SELECT 
    d.name AS database_name,
    d.compatibility_level,
    CASE d.compatibility_level
        WHEN 100 THEN 'SQL 2008'
        WHEN 110 THEN 'SQL 2012'
        WHEN 120 THEN 'SQL 2014'
        WHEN 130 THEN 'SQL 2016'
        WHEN 140 THEN 'SQL 2017'
        WHEN 150 THEN 'SQL 2019'
        WHEN 160 THEN 'SQL 2022'
        ELSE 'Other'
    END AS compat_version,
    SERVERPROPERTY('ProductMajorVersion') AS server_version,
    CASE 
        WHEN d.compatibility_level < 
            CASE CAST(SERVERPROPERTY('ProductMajorVersion') AS INT)
                WHEN 13 THEN 130  -- 2016
                WHEN 14 THEN 140  -- 2017
                WHEN 15 THEN 150  -- 2019
                WHEN 16 THEN 160  -- 2022
            END
        THEN '🟡 Below server version — missing optimizer improvements'
        ELSE '🟢 Matches server version'
    END AS assessment
FROM sys.databases d
WHERE d.database_id > 4  -- Skip system databases
ORDER BY d.compatibility_level;
