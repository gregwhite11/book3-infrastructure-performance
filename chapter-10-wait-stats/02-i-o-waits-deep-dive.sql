-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 10: Wait Statistics — Reading the Server’s Vital Signs
-- Section: I/O Waits Deep Dive
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- I/O wait analysis with file-level correlation
-- When PAGEIOLATCH is your top wait, this tells you which files are slow
SELECT 
    'I/O Wait Summary' AS section,
    wait_type,
    waiting_tasks_count,
    wait_time_ms / 1000 AS wait_seconds,
    wait_time_ms / NULLIF(waiting_tasks_count, 0) AS avg_wait_ms,
    CASE 
        WHEN wait_type = 'PAGEIOLATCH_SH' THEN 'Data page reads from disk (buffer pool miss)'
        WHEN wait_type = 'PAGEIOLATCH_EX' THEN 'Data page reads for modification'
        WHEN wait_type = 'WRITELOG' THEN 'Transaction log writes (commit latency)'
        WHEN wait_type = 'ASYNC_IO_COMPLETION' THEN 'Async I/O operations (backups, bulk ops)'
        WHEN wait_type = 'IO_COMPLETION' THEN 'Non-page I/O (sorts, hashes spilling to disk)'
    END AS meaning
FROM sys.dm_os_wait_stats
WHERE wait_type IN ('PAGEIOLATCH_SH','PAGEIOLATCH_EX','PAGEIOLATCH_UP',
                    'WRITELOG','ASYNC_IO_COMPLETION','IO_COMPLETION')
AND waiting_tasks_count > 0
ORDER BY wait_time_ms DESC;
