-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: Building Comparison Reports: Current vs Baseline
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Compare current metrics against your baseline
-- "Is right now normal, or is something wrong?"
DECLARE @BaselineStart DATETIME2 = DATEADD(DAY, -14, SYSDATETIME());
DECLARE @BaselineEnd DATETIME2 = DATEADD(DAY, -1, SYSDATETIME());

SELECT
    m.Metric,
    m.CurrentValue,
    b.AvgBaseline,
    b.P95Baseline,
    CASE 
        WHEN m.Metric IN ('Page Life Expectancy', 'Available Memory MB')
            THEN CASE  -- Lower is worse for these metrics
                WHEN m.CurrentValue < b.AvgBaseline * 0.5 THEN '🔴 CRITICAL: Well below normal'
                WHEN m.CurrentValue < b.AvgBaseline * 0.75 THEN '🟡 WARNING: Below normal'
                ELSE '🟢 NORMAL'
            END
        ELSE  -- Higher is worse for CPU, waits, etc.
            CASE 
                WHEN m.CurrentValue > b.P95Baseline THEN '🔴 CRITICAL: Above P95'
                WHEN m.CurrentValue > b.AvgBaseline * 1.5 THEN '🟡 WARNING: Above normal'
                ELSE '🟢 NORMAL'
            END
    END AS Assessment
FROM (
    -- Current values (latest capture)
    SELECT 'Batch Requests/sec' AS Metric, BatchRequestsSec AS CurrentValue
    FROM dbo.BaselineMetrics WHERE CaptureID = (SELECT MAX(CaptureID) FROM dbo.BaselineMetrics)
    UNION ALL
    SELECT 'SQL Server CPU %', SQLServerCPUPct
    FROM dbo.BaselineMetrics WHERE CaptureID = (SELECT MAX(CaptureID) FROM dbo.BaselineMetrics)
    UNION ALL
    SELECT 'Page Life Expectancy', PageLifeExpectancy
    FROM dbo.BaselineMetrics WHERE CaptureID = (SELECT MAX(CaptureID) FROM dbo.BaselineMetrics)
    UNION ALL
    SELECT 'Available Memory MB', AvailableMemoryMB
    FROM dbo.BaselineMetrics WHERE CaptureID = (SELECT MAX(CaptureID) FROM dbo.BaselineMetrics)
    UNION ALL
    SELECT 'Memory Grants Pending', MemoryGrantsPending
    FROM dbo.BaselineMetrics WHERE CaptureID = (SELECT MAX(CaptureID) FROM dbo.BaselineMetrics)
) m
CROSS APPLY (
    -- Baseline averages and percentiles
    SELECT 
        AVG(CASE m.Metric 
            WHEN 'Batch Requests/sec' THEN CAST(BatchRequestsSec AS FLOAT)
            WHEN 'SQL Server CPU %' THEN CAST(SQLServerCPUPct AS FLOAT)
            WHEN 'Page Life Expectancy' THEN CAST(PageLifeExpectancy AS FLOAT)
            WHEN 'Available Memory MB' THEN CAST(AvailableMemoryMB AS FLOAT)
            WHEN 'Memory Grants Pending' THEN CAST(MemoryGrantsPending AS FLOAT)
        END) AS AvgBaseline,
        PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY 
            CASE m.Metric 
                WHEN 'Batch Requests/sec' THEN CAST(BatchRequestsSec AS FLOAT)
                WHEN 'SQL Server CPU %' THEN CAST(SQLServerCPUPct AS FLOAT)
                WHEN 'Page Life Expectancy' THEN CAST(PageLifeExpectancy AS FLOAT)
                WHEN 'Available Memory MB' THEN CAST(AvailableMemoryMB AS FLOAT)
                WHEN 'Memory Grants Pending' THEN CAST(MemoryGrantsPending AS FLOAT)
            END
        ) OVER() AS P95Baseline
    FROM dbo.BaselineMetrics
    WHERE CaptureTime BETWEEN @BaselineStart AND @BaselineEnd
) b;
