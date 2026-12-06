-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: Blocked Process Threshold
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Extended Events session to capture blocked process reports
CREATE EVENT SESSION [BlockedProcessCapture] ON SERVER
ADD EVENT sqlserver.blocked_process_report(
    ACTION(
        sqlserver.database_name,
        sqlserver.session_id,
        sqlserver.sql_text,
        sqlserver.username
    )
)
ADD TARGET package0.event_file(
    SET filename = N'BlockedProcessReports',
    max_file_size = 100,  -- MB per file
    max_rollover_files = 5
)
WITH (
    MAX_MEMORY = 8192 KB,
    EVENT_RETENTION_MODE = ALLOW_SINGLE_EVENT_LOSS,
    MAX_DISPATCH_LATENCY = 5 SECONDS,
    STARTUP_STATE = ON
);
GO

ALTER EVENT SESSION [BlockedProcessCapture] ON SERVER STATE = START;
GO
