-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: Establishing Statistical Norms
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Calculate your server's normal operating ranges
-- Run after at least 24 hours of baseline collection (ideally 2+ weeks)
SELECT 
    'Batch Requests/sec' AS Metric,
    MIN(BatchRequestsSec) AS [Min],
    AVG(BatchRequestsSec) AS [Avg],
    -- Median (P50)
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY BatchRequestsSec) 
        OVER() AS [P50_Median],
    -- 95th percentile (your "busy but normal" threshold)
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY BatchRequestsSec) 
        OVER() AS [P95],
    -- 99th percentile (your "something unusual is happening" threshold)
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY BatchRequestsSec) 
        OVER() AS [P99],
    MAX(BatchRequestsSec) AS [Max]
FROM dbo.BaselineMetrics
WHERE CaptureTime >= DATEADD(DAY, -14, SYSDATETIME())  -- Last 2 weeks

UNION ALL

SELECT 
    'Page Life Expectancy',
    MIN(PageLifeExpectancy), AVG(PageLifeExpectancy),
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY PageLifeExpectancy) OVER(),
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY PageLifeExpectancy) OVER(),
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY PageLifeExpectancy) OVER(),
    MAX(PageLifeExpectancy)
FROM dbo.BaselineMetrics
WHERE CaptureTime >= DATEADD(DAY, -14, SYSDATETIME())

UNION ALL

SELECT 
    'SQL Server CPU %',
    MIN(SQLServerCPUPct), AVG(SQLServerCPUPct),
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY SQLServerCPUPct) OVER(),
    PERCENTILE_CONT(0.95) WITHIN GROUP (ORDER BY SQLServerCPUPct) OVER(),
    PERCENTILE_CONT(0.99) WITHIN GROUP (ORDER BY SQLServerCPUPct) OVER(),
    MAX(SQLServerCPUPct)
FROM dbo.BaselineMetrics
WHERE CaptureTime >= DATEADD(DAY, -14, SYSDATETIME());
