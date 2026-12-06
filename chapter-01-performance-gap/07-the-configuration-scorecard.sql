-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: The Configuration Scorecard
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard Check #1: Can we even see the full configuration?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'Instance' AS Category,
    'show advanced options' AS CheckName,
    CAST(value_in_use AS NVARCHAR(50)) AS CurrentValue,
    '1' AS RecommendedValue,
    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'R' END AS Grade,
    CASE 
        WHEN value_in_use = 1 
        THEN 'Advanced options visible. Full configuration audit possible.'
        ELSE 'Advanced options hidden. Cannot audit full sp_configure settings. Enable immediately.'
    END AS Details,
    CASE 
        WHEN value_in_use = 0 
        THEN 'EXEC sp_configure ''show advanced options'', 1; RECONFIGURE;'
        ELSE NULL 
    END AS RemediationSQL,
    'Ch01' AS ChapterRef
FROM sys.configurations
WHERE name = 'show advanced options';
