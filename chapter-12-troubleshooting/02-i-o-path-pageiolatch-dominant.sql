-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: I/O Path (PAGEIOLATCH dominant)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Deep dive: Storage I/O
-- Which files are slow? How bad is it?
SELECT TOP 10
    DB_NAME(vfs.database_id) AS db, mf.name AS [file], mf.type_desc,
    CASE WHEN num_of_reads = 0 THEN 0 ELSE io_stall_read_ms / num_of_reads END AS avg_read_ms,
    CASE WHEN num_of_writes = 0 THEN 0 ELSE io_stall_write_ms / num_of_writes END AS avg_write_ms,
    (SELECT COUNT(*) FROM sys.dm_io_pending_io_requests p 
     WHERE p.io_handle = vfs.file_handle) AS pending_ios
FROM sys.dm_io_virtual_file_stats(NULL, NULL) vfs
JOIN sys.master_files mf ON vfs.database_id = mf.database_id AND vfs.file_id = mf.file_id
ORDER BY (io_stall_read_ms + io_stall_write_ms) DESC;
