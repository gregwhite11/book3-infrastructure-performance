-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 14: Proactive Performance Management
-- Section: Trend Analysis and Capacity Planning
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Growth rate analysis: database sizes over time
-- Requires baseline file size data from Chapter 2 collection
SELECT 
    DatabaseName,
    MIN(CaptureTime) AS first_capture,
    MAX(CaptureTime) AS latest_capture,
    DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) AS days_tracked,
    MIN(TotalSizeMB) AS initial_size_mb,
    MAX(TotalSizeMB) AS current_size_mb,
    MAX(TotalSizeMB) - MIN(TotalSizeMB) AS growth_mb,
    CASE WHEN DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) > 0
         THEN CAST((MAX(TotalSizeMB) - MIN(TotalSizeMB)) * 1.0 / 
              DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) AS DECIMAL(10,2))
         ELSE 0 END AS daily_growth_mb,
    -- Project when disk will fill (simple linear projection)
    CASE WHEN (MAX(TotalSizeMB) - MIN(TotalSizeMB)) > 0
         AND DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) > 0
         THEN CAST(
            (SELECT SUM(size * 8.0 / 1024) FROM sys.master_files 
             WHERE database_id = DB_ID(DatabaseName))  -- Available on current volume
            / ((MAX(TotalSizeMB) - MIN(TotalSizeMB)) * 1.0 / 
               DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)))
            AS INT)
         ELSE NULL END AS est_days_to_capacity
FROM (
    SELECT 
        DB_NAME(database_id) AS DatabaseName,
        CaptureTime,
        SUM(size_mb) AS TotalSizeMB
    FROM dbo.BaselineIOStats  -- Adapt to your baseline table structure
    GROUP BY database_id, CaptureTime
) growth
GROUP BY DatabaseName
HAVING DATEDIFF(DAY, MIN(CaptureTime), MAX(CaptureTime)) > 7
ORDER BY daily_growth_mb DESC;
