-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: Scenario 4: “Performance Degraded After an Upgrade”
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Quick post-upgrade regression check via Query Store
SELECT TOP 10
    q.query_id, qt.query_sql_text,
    MAX(CASE WHEN rsi.start_time < @UpgradeDate THEN rs.avg_duration END) / 1000 AS before_avg_ms,
    MAX(CASE WHEN rsi.start_time >= @UpgradeDate THEN rs.avg_duration END) / 1000 AS after_avg_ms
FROM sys.query_store_query q
JOIN sys.query_store_query_text qt ON q.query_text_id = qt.query_text_id
JOIN sys.query_store_plan p ON q.query_id = p.query_id
JOIN sys.query_store_runtime_stats rs ON p.plan_id = rs.plan_id
JOIN sys.query_store_runtime_stats_interval rsi ON rs.runtime_stats_interval_id = rsi.runtime_stats_interval_id
GROUP BY q.query_id, qt.query_sql_text
HAVING MAX(CASE WHEN rsi.start_time >= @UpgradeDate THEN rs.avg_duration END) >
       MAX(CASE WHEN rsi.start_time < @UpgradeDate THEN rs.avg_duration END) * 2
ORDER BY (MAX(CASE WHEN rsi.start_time >= @UpgradeDate THEN rs.avg_duration END) -
          MAX(CASE WHEN rsi.start_time < @UpgradeDate THEN rs.avg_duration END)) DESC;
