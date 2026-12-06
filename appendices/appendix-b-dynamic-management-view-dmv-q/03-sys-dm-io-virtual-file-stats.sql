-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix B: Dynamic Management View (DMV) Quick Reference
-- Section: sys.dm_io_virtual_file_stats
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- I/O latency by database file
SELECT 
    DB_NAME(database_id) AS database_name,
    file_id,
    num_of_reads,
    num_of_writes,
    io_stall_read_ms / NULLIF(num_of_reads, 0) AS avg_read_latency_ms,
    io_stall_write_ms / NULLIF(num_of_writes, 0) AS avg_write_latency_ms
FROM sys.dm_io_virtual_file_stats(NULL, NULL)
WHERE num_of_reads > 0 OR num_of_writes > 0
ORDER BY io_stall_read_ms + io_stall_write_ms DESC;
