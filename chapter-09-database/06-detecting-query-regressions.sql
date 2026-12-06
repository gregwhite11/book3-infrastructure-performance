-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Detecting Query Regressions
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Top regressed queries from Query Store
-- Queries that got slower in the recent period compared to history
SELECT TOP 10
    q.query_id,
    qt.query_sql_text,
    recent.avg_duration_recent_ms,
    history.avg_duration_history_ms,
    CAST(recent.avg_duration_recent_ms / NULLIF(history.avg_duration_history_ms, 0) 
         AS DECIMAL(10,2)) AS regression_factor,
    recent.count_recent_executions,
    recent.plan_id AS current_plan_id,
    history.plan_id AS historical_plan_id
FROM sys.query_store_query q
JOIN sys.query_store_query_text qt ON q.query_text_id = qt.query_text_id
CROSS APPLY (
    -- Recent period (last 24 hours)
    SELECT TOP 1
        p.plan_id,
        AVG(rs.avg_duration) / 1000.0 AS avg_duration_recent_ms,
        SUM(rs.count_executions) AS count_recent_executions
    FROM sys.query_store_plan p
    JOIN sys.query_store_runtime_stats rs ON p.plan_id = rs.plan_id
    JOIN sys.query_store_runtime_stats_interval rsi ON rs.runtime_stats_interval_id = rsi.runtime_stats_interval_id
    WHERE p.query_id = q.query_id
      AND rsi.start_time >= DATEADD(HOUR, -24, GETUTCDATE())
    GROUP BY p.plan_id
    ORDER BY AVG(rs.avg_duration) DESC
) recent
CROSS APPLY (
    -- Historical period (7-30 days ago)
    SELECT TOP 1
        p.plan_id,
        AVG(rs.avg_duration) / 1000.0 AS avg_duration_history_ms
    FROM sys.query_store_plan p
    JOIN sys.query_store_runtime_stats rs ON p.plan_id = rs.plan_id
    JOIN sys.query_store_runtime_stats_interval rsi ON rs.runtime_stats_interval_id = rsi.runtime_stats_interval_id
    WHERE p.query_id = q.query_id
      AND rsi.start_time BETWEEN DATEADD(DAY, -30, GETUTCDATE()) AND DATEADD(DAY, -7, GETUTCDATE())
    GROUP BY p.plan_id
    ORDER BY AVG(rs.avg_duration) ASC
) history
WHERE recent.avg_duration_recent_ms > history.avg_duration_history_ms * 2  -- At least 2x slower
  AND recent.count_recent_executions > 10  -- Enough data to be meaningful
ORDER BY (recent.avg_duration_recent_ms - history.avg_duration_history_ms) 
         * recent.count_recent_executions DESC;  -- Impact = slowdown × frequency
