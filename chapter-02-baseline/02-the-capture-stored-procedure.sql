-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: The Capture Stored Procedure
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

CREATE OR ALTER PROCEDURE dbo.usp_CaptureBaseline
AS
BEGIN
    SET NOCOUNT ON;

    -- Capture instance metrics from performance counters
    DECLARE @BatchRequests BIGINT, @Compilations BIGINT, 
            @ReCompilations BIGINT, @UserConnections INT,
            @PLE BIGINT, @MemoryGrantsPending INT,
            @TargetMemMB BIGINT, @TotalMemMB BIGINT;

    SELECT @BatchRequests = cntr_value 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'Batch Requests/sec';

    SELECT @Compilations = cntr_value 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'SQL Compilations/sec';

    SELECT @ReCompilations = cntr_value 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'SQL Re-Compilations/sec';

    SELECT @UserConnections = cntr_value 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'User Connections';

    SELECT @PLE = cntr_value 
    FROM sys.dm_os_performance_counters 
    WHERE object_name LIKE '%Buffer Manager%' 
      AND counter_name = 'Page life expectancy';

    SELECT @MemoryGrantsPending = cntr_value 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'Memory Grants Pending';

    SELECT @TargetMemMB = cntr_value / 1024 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'Target Server Memory (KB)';

    SELECT @TotalMemMB = cntr_value / 1024 
    FROM sys.dm_os_performance_counters 
    WHERE counter_name = 'Total Server Memory (KB)';

    -- Get CPU from ring buffer (last snapshot)
    DECLARE @SQLServerCPU INT, @TotalCPU INT;
    
    SELECT TOP 1 
        @SQLServerCPU = SQLProcessUtilization,
        @TotalCPU = SystemIdle
    FROM (
        SELECT 
            record.value('(./Record/SchedulerMonitorEvent/SystemHealth/ProcessUtilization)[1]', 'int') AS SQLProcessUtilization,
            100 - record.value('(./Record/SchedulerMonitorEvent/SystemHealth/SystemIdle)[1]', 'int') AS TotalCPU,
            record.value('(./Record/@id)[1]', 'int') AS record_id
        FROM (
            SELECT CAST(record AS XML) AS record
            FROM sys.dm_os_ring_buffers
            WHERE ring_buffer_type = N'RING_BUFFER_SCHEDULER_MONITOR'
              AND record LIKE '%<SystemHealth>%'
        ) AS x
    ) AS y
    ORDER BY record_id DESC;

    SET @TotalCPU = ISNULL(@TotalCPU, 0);

    -- Insert metrics
    INSERT INTO dbo.BaselineMetrics (
        BatchRequestsSec, CompilationsSec, ReCompilationsSec,
        UserConnections, SQLServerCPUPct, TotalCPUPct,
        AvailableMemoryMB, PageLifeExpectancy, MemoryGrantsPending,
        TargetServerMemoryMB, TotalServerMemoryMB, PendingIORequests
    )
    SELECT 
        @BatchRequests, @Compilations, @ReCompilations,
        @UserConnections, @SQLServerCPU, @TotalCPU,
        available_physical_memory_kb / 1024,
        @PLE, @MemoryGrantsPending,
        @TargetMemMB, @TotalMemMB,
        (SELECT COUNT(*) FROM sys.dm_io_pending_io_requests);

    -- Capture wait stats (filtered, top 20 only)
    INSERT INTO dbo.BaselineWaitStats (WaitType, WaitingTasks, WaitTimeMs, SignalWaitTimeMs)
    SELECT TOP 20
        wait_type, waiting_tasks_count, wait_time_ms, signal_wait_time_ms
    FROM sys.dm_os_wait_stats
    WHERE wait_type NOT IN (
        'CLR_SEMAPHORE','LAZYWRITER_SLEEP','RESOURCE_QUEUE',
        'SLEEP_TASK','SLEEP_SYSTEMTASK','SQLTRACE_BUFFER_FLUSH',
        'WAITFOR','LOGMGR_QUEUE','CHECKPOINT_QUEUE',
        'REQUEST_FOR_DEADLOCK_SEARCH','XE_TIMER_EVENT',
        'BROKER_TO_FLUSH','BROKER_TASK_STOP','CLR_MANUAL_EVENT',
        'CLR_AUTO_EVENT','DISPATCHER_QUEUE_SEMAPHORE',
        'FT_IFTS_SCHEDULER_IDLE_WAIT','XE_DISPATCHER_WAIT',
        'XE_DISPATCHER_JOIN','HADR_FILESTREAM_IOMGR_IOCOMPLETION',
        'SP_SERVER_DIAGNOSTICS_SLEEP','DIRTY_PAGE_POLL',
        'QDS_PERSIST_TASK_MAIN_LOOP_SLEEP',
        'QDS_ASYNC_QUEUE','QDS_CLEANUP_STALE_QUERIES_TASK_MAIN_LOOP_SLEEP',
        'WAIT_XTP_CKPT_CLOSE'
    )
    AND waiting_tasks_count > 0
    ORDER BY wait_time_ms DESC;

    -- Capture I/O stats per database per file type
    INSERT INTO dbo.BaselineIOStats (
        DatabaseName, FileType, ReadLatencyMs, WriteLatencyMs,
        IOStallReadMs, IOStallWriteMs, NumReads, NumWrites
    )
    SELECT 
        DB_NAME(vfs.database_id) AS DatabaseName,
        CASE WHEN mf.type = 0 THEN 'DATA' ELSE 'LOG' END AS FileType,
        CASE WHEN num_of_reads = 0 THEN 0 
             ELSE CAST(io_stall_read_ms AS DECIMAL(10,2)) / num_of_reads 
        END AS ReadLatencyMs,
        CASE WHEN num_of_writes = 0 THEN 0 
             ELSE CAST(io_stall_write_ms AS DECIMAL(10,2)) / num_of_writes 
        END AS WriteLatencyMs,
        io_stall_read_ms,
        io_stall_write_ms,
        num_of_reads,
        num_of_writes
    FROM sys.dm_io_virtual_file_stats(NULL, NULL) vfs
    JOIN sys.master_files mf 
        ON vfs.database_id = mf.database_id 
        AND vfs.file_id = mf.file_id
    WHERE DB_NAME(vfs.database_id) IS NOT NULL;

END;
GO
