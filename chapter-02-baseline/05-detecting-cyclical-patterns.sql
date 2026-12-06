-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: Detecting Cyclical Patterns
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Identify hourly patterns in your workload
-- Run after 2+ weeks of collection for reliable patterns
SELECT 
    DATEPART(HOUR, CaptureTime) AS HourOfDay,
    DATENAME(WEEKDAY, CaptureTime) AS DayOfWeek,
    AVG(BatchRequestsSec) AS AvgBatchRequests,
    AVG(SQLServerCPUPct) AS AvgCPU,
    AVG(PageLifeExpectancy) AS AvgPLE,
    COUNT(*) AS SampleCount
FROM dbo.BaselineMetrics
WHERE CaptureTime >= DATEADD(DAY, -14, SYSDATETIME())
GROUP BY DATEPART(HOUR, CaptureTime), DATENAME(WEEKDAY, CaptureTime)
ORDER BY 
    CASE DATENAME(WEEKDAY, CaptureTime)
        WHEN 'Monday' THEN 1 WHEN 'Tuesday' THEN 2
        WHEN 'Wednesday' THEN 3 WHEN 'Thursday' THEN 4
        WHEN 'Friday' THEN 5 WHEN 'Saturday' THEN 6
        WHEN 'Sunday' THEN 7
    END,
    DATEPART(HOUR, CaptureTime);
