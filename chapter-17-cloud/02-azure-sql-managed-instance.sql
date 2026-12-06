-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 17: Azure SQL and Cloud Configuration
-- Section: Azure SQL Managed Instance
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Managed Instance configuration audit
SELECT name, value_in_use, description
FROM sys.configurations
WHERE name IN ('max degree of parallelism', 'cost threshold for parallelism',
    'optimize for ad hoc workloads', 'backup compression default',
    'blocked process threshold (s)', 'max server memory (MB)')
ORDER BY name;
