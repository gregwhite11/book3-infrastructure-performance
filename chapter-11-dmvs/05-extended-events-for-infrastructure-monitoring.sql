-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 11: Performance Counters and DMV Diagnostics
-- Section: Extended Events for Infrastructure Monitoring
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- XE session: I/O latency spike detection
-- Fires when any single I/O operation exceeds 100ms
CREATE EVENT SESSION [IOLatencySpikes] ON SERVER
ADD EVENT sqlserver.file_read_completed(
    WHERE duration > 100000),  -- 100ms in microseconds
ADD EVENT sqlserver.file_write_completed(
    WHERE duration > 100000)
ADD TARGET package0.event_file(
    SET filename = N'IOLatencySpikes', max_file_size = 50, max_rollover_files = 3)
WITH (MAX_MEMORY = 4096 KB, STARTUP_STATE = ON);
GO
ALTER EVENT SESSION [IOLatencySpikes] ON SERVER STATE = START;
