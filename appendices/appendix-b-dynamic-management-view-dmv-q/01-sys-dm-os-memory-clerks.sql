-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix B: Dynamic Management View (DMV) Quick Reference
-- Section: sys.dm_os_memory_clerks
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

SELECT TOP 10
    type,
    SUM(pages_kb) / 1024 AS memory_mb
FROM sys.dm_os_memory_clerks
GROUP BY type
ORDER BY SUM(pages_kb) DESC;
