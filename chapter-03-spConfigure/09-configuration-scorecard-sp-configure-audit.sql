-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: Configuration Scorecard: sp_configure Audit
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 3: sp_configure Management

-- Check: Are advanced options visible?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 
    'Instance', 'show advanced options',
    CAST(value_in_use AS NVARCHAR(50)), '1',
    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'R' END,
    CASE WHEN value_in_use = 1 
        THEN 'Advanced options visible. Full audit possible.'
        ELSE 'Cannot see advanced settings. Half the cockpit is dark.'
    END,
    CASE WHEN value_in_use = 0 
        THEN 'EXEC sp_configure ''show advanced options'', 1; RECONFIGURE;'
    END,
    'Ch03'
FROM sys.configurations WHERE name = 'show advanced options';

-- Check: Any pending configuration changes?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Instance', 'Pending Configuration Changes',
    CAST(COUNT(*) AS NVARCHAR(10)) + ' settings with pending changes',
    '0 pending changes',
    CASE WHEN COUNT(*) = 0 THEN 'G' 
         WHEN COUNT(*) <= 2 THEN 'Y'
         ELSE 'R' 
    END,
    CASE WHEN COUNT(*) = 0 
        THEN 'All configured values match running values.'
        ELSE 'Settings have been changed but not applied. Run RECONFIGURE or restart as needed.'
    END,
    'Ch03'
FROM sys.configurations
WHERE value != value_in_use;

-- Check: Is change management deployed?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Instance', 'Configuration Change Management',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'ConfigChangeLog' AND type = 'U')
        THEN 'Deployed' ELSE 'Not deployed' END,
    'Deployed',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'ConfigChangeLog' AND type = 'U')
        THEN 'G' ELSE 'Y' END,
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'ConfigChangeLog' AND type = 'U')
        THEN 'Change management framework is in place. Changes are being tracked.'
        ELSE 'No change management for sp_configure. Deploy the framework from Chapter 3.'
    END,
    'Ch03';

-- Check: Gold standard configuration defined?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Instance', 'Gold Standard Config Defined',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'GoldStandardConfig' AND type = 'U')
        THEN 'Defined' ELSE 'Not defined' END,
    'Defined',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'GoldStandardConfig' AND type = 'U')
        THEN 'G' ELSE 'Y' END,
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'GoldStandardConfig' AND type = 'U')
        THEN 'Gold standard configuration exists. Drift detection available.'
        ELSE 'No gold standard defined. Cannot detect configuration drift.'
    END,
    'Ch03';
