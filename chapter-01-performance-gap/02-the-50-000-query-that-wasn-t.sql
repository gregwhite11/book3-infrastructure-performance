-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: The $50,000 Query That Wasn’t
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- The four changes that fixed an 18-month performance problem
EXEC sp_configure 'max server memory (MB)', 57344;  -- 56 GB
EXEC sp_configure 'max degree of parallelism', 4;
EXEC sp_configure 'cost threshold for parallelism', 50;
EXEC sp_configure 'optimize for ad hoc workloads', 1;
RECONFIGURE;
