-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: Blocked Process Threshold
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check current setting
SELECT 
    name, 
    value_in_use,
    CASE 
        WHEN value_in_use = 0 THEN '🔴 Disabled — blocking is invisible until someone complains'
        WHEN value_in_use > 15 THEN '🟡 Set high — long blocks will go undetected'
        WHEN value_in_use BETWEEN 5 AND 10 THEN '🟢 Good range for most workloads'
        ELSE '📌 Very aggressive — review for false positives'
    END AS assessment
FROM sys.configurations
WHERE name = 'blocked process threshold (s)';

-- Set to 5 seconds (recommended for OLTP)
EXEC sp_configure 'blocked process threshold (s)', 5;
RECONFIGURE;
