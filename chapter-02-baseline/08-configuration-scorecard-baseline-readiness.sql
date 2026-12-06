-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: Configuration Scorecard: Baseline Readiness
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 2: Baseline Readiness
-- Run these after deploying the baseline collection system

-- Check: Is baseline collection deployed?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Baseline' AS Category,
    'Baseline Collection Deployed' AS CheckName,
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.objects 
        WHERE name = 'BaselineMetrics' AND type = 'U'
    ) THEN 'Yes' ELSE 'No' END AS CurrentValue,
    'Yes' AS RecommendedValue,
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.objects 
        WHERE name = 'BaselineMetrics' AND type = 'U'
    ) THEN 'G' ELSE 'R' END AS Grade,
    CASE WHEN EXISTS (
        SELECT 1 FROM sys.objects 
        WHERE name = 'BaselineMetrics' AND type = 'U'
    ) 
    THEN 'Baseline collection tables exist. Verify data is being captured.'
    ELSE 'No baseline collection found. Deploy the baseline system from Chapter 2 immediately.'
    END AS Details,
    'Ch02' AS ChapterRef;

-- Check: Is baseline data recent?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Baseline' AS Category,
    'Baseline Data Currency' AS CheckName,
    CAST(DATEDIFF(HOUR, MAX(CaptureTime), SYSDATETIME()) AS NVARCHAR(20)) + ' hours old' AS CurrentValue,
    'Less than 1 hour old' AS RecommendedValue,
    CASE 
        WHEN DATEDIFF(HOUR, MAX(CaptureTime), SYSDATETIME()) <= 1 THEN 'G'
        WHEN DATEDIFF(HOUR, MAX(CaptureTime), SYSDATETIME()) <= 24 THEN 'Y'
        ELSE 'R'
    END AS Grade,
    CASE 
        WHEN DATEDIFF(HOUR, MAX(CaptureTime), SYSDATETIME()) <= 1 
            THEN 'Baseline collection is active and current.'
        WHEN DATEDIFF(HOUR, MAX(CaptureTime), SYSDATETIME()) <= 24 
            THEN 'Baseline data is stale. Check SQL Agent job status.'
        ELSE 'Baseline collection has stopped or never started. Investigate immediately.'
    END AS Details,
    'Ch02' AS ChapterRef
FROM dbo.BaselineMetrics;

-- Check: Sufficient baseline history?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 
    'Baseline' AS Category,
    'Baseline History Depth' AS CheckName,
    CAST(DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) AS NVARCHAR(20)) + ' days' AS CurrentValue,
    '14+ days' AS RecommendedValue,
    CASE 
        WHEN DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) >= 14 THEN 'G'
        WHEN DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) >= 3 THEN 'Y'
        ELSE 'R'
    END AS Grade,
    CASE 
        WHEN DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) >= 14 
            THEN 'Sufficient history for reliable statistical analysis.'
        WHEN DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) >= 3 
            THEN 'Minimal history available. Continue collecting for more reliable baselines.'
        ELSE 'Insufficient history. Baselines require at least 2 weeks for meaningful patterns.'
    END AS Details,
    'Ch02' AS ChapterRef
FROM dbo.BaselineMetrics;
