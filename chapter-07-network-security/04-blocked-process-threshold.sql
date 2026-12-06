-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: Blocked Process Threshold
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Query captured blocked process reports
SELECT 
    event_data.value('(event/@timestamp)[1]', 'datetime2') AS event_time,
    event_data.value('(event/data[@name="duration"]/value)[1]', 'bigint') / 1000 AS duration_ms,
    event_data.value('(event/data[@name="database_name"]/value)[1]', 'nvarchar(128)') AS database_name,
    -- Blocked process details
    blocked.value('(process/@spid)[1]', 'int') AS blocked_spid,
    blocked.value('(process/inputbuf)[1]', 'nvarchar(max)') AS blocked_query,
    -- Blocking process details
    blocker.value('(process/@spid)[1]', 'int') AS blocker_spid,
    blocker.value('(process/inputbuf)[1]', 'nvarchar(max)') AS blocker_query
FROM (
    SELECT CAST(event_data AS XML) AS event_data
    FROM sys.fn_xe_file_target_read_file(
        N'BlockedProcessReports*.xel', NULL, NULL, NULL)
) AS xevents
CROSS APPLY event_data.nodes('//blocked-process-report/blocked-process') AS b(blocked)
CROSS APPLY event_data.nodes('//blocked-process-report/blocking-process') AS bl(blocker)
ORDER BY event_time DESC;
