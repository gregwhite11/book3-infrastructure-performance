-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: Network Configuration
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Network and protocol audit
SELECT 
    name, value_in_use,
    CASE name
        WHEN 'network packet size (B)' THEN
            CASE WHEN value_in_use = 4096 THEN '🟢 Default (4096) — fine for most workloads'
                 WHEN value_in_use > 4096 THEN '📌 Larger packets (' + CAST(value_in_use AS VARCHAR) + ') — verify bulk operation benefit'
                 ELSE '🟡 Below default — unusual'
            END
        WHEN 'remote login timeout (s)' THEN
            CASE WHEN value_in_use = 10 THEN '🟢 Default (10s)'
                 WHEN value_in_use > 30 THEN '🟡 Long timeout — linked server issues may hide'
                 ELSE '📌 ' + CAST(value_in_use AS VARCHAR) + ' seconds'
            END
        WHEN 'remote query timeout (s)' THEN
            CASE WHEN value_in_use = 600 THEN '🟢 Default (600s / 10 min)'
                 WHEN value_in_use = 0 THEN '🟡 No timeout — linked server queries can run indefinitely'
                 ELSE '📌 ' + CAST(value_in_use AS VARCHAR) + ' seconds'
            END
    END AS assessment
FROM sys.configurations
WHERE name IN (
    'network packet size (B)', 'remote login timeout (s)', 'remote query timeout (s)'
);
