-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 14: Proactive Performance Management
-- Section: Performance Regression Detection
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Weekly performance regression detection
-- Compares this week's metrics against last week's
DECLARE @ThisWeekStart DATETIME2 = DATEADD(DAY, -7, SYSDATETIME());
DECLARE @LastWeekStart DATETIME2 = DATEADD(DAY, -14, SYSDATETIME());
DECLARE @LastWeekEnd DATETIME2 = DATEADD(DAY, -7, SYSDATETIME());

SELECT 
    'Batch Requests/sec' AS metric,
    this_week.avg_value AS this_week_avg,
    last_week.avg_value AS last_week_avg,
    CASE WHEN last_week.avg_value = 0 THEN 0
         ELSE CAST(100.0 * (this_week.avg_value - last_week.avg_value) / last_week.avg_value AS DECIMAL(5,1))
    END AS change_pct,
    CASE 
        WHEN this_week.avg_value > last_week.avg_value * 1.25 THEN '🟡 +25% workload increase'
        WHEN this_week.avg_value < last_week.avg_value * 0.75 THEN '🟡 -25% workload decrease'
        ELSE '🟢 Stable'
    END AS assessment
FROM (SELECT AVG(CAST(BatchRequestsSec AS FLOAT)) AS avg_value 
      FROM dbo.BaselineMetrics WHERE CaptureTime >= @ThisWeekStart) this_week
CROSS JOIN (SELECT AVG(CAST(BatchRequestsSec AS FLOAT)) AS avg_value 
            FROM dbo.BaselineMetrics WHERE CaptureTime BETWEEN @LastWeekStart AND @LastWeekEnd) last_week

UNION ALL

SELECT 'Page Life Expectancy',
    tw.avg_value, lw.avg_value,
    CASE WHEN lw.avg_value = 0 THEN 0
         ELSE CAST(100.0 * (tw.avg_value - lw.avg_value) / lw.avg_value AS DECIMAL(5,1)) END,
    CASE WHEN tw.avg_value < lw.avg_value * 0.75 THEN '🔴 PLE dropped >25% — memory pressure increasing'
         WHEN tw.avg_value < lw.avg_value * 0.90 THEN '🟡 PLE declining'
         ELSE '🟢 Stable' END
FROM (SELECT AVG(CAST(PageLifeExpectancy AS FLOAT)) AS avg_value 
      FROM dbo.BaselineMetrics WHERE CaptureTime >= @ThisWeekStart) tw
CROSS JOIN (SELECT AVG(CAST(PageLifeExpectancy AS FLOAT)) AS avg_value 
            FROM dbo.BaselineMetrics WHERE CaptureTime BETWEEN @LastWeekStart AND @LastWeekEnd) lw

UNION ALL

SELECT 'SQL Server CPU %',
    tw.avg_value, lw.avg_value,
    CASE WHEN lw.avg_value = 0 THEN 0
         ELSE CAST(100.0 * (tw.avg_value - lw.avg_value) / lw.avg_value AS DECIMAL(5,1)) END,
    CASE WHEN tw.avg_value > lw.avg_value * 1.50 THEN '🔴 CPU up >50% — investigate workload changes'
         WHEN tw.avg_value > lw.avg_value * 1.25 THEN '🟡 CPU trending up'
         ELSE '🟢 Stable' END
FROM (SELECT AVG(CAST(SQLServerCPUPct AS FLOAT)) AS avg_value 
      FROM dbo.BaselineMetrics WHERE CaptureTime >= @ThisWeekStart) tw
CROSS JOIN (SELECT AVG(CAST(SQLServerCPUPct AS FLOAT)) AS avg_value 
            FROM dbo.BaselineMetrics WHERE CaptureTime BETWEEN @LastWeekStart AND @LastWeekEnd) lw;
