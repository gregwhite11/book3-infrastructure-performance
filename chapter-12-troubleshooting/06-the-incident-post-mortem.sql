-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: The Incident Post-Mortem
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Incident data collector — run this during or immediately after an incident
-- Saves all diagnostic output to a table for post-mortem analysis
CREATE TABLE dbo.IncidentCapture (
    IncidentID      INT IDENTITY(1,1),
    CaptureTime     DATETIME2 DEFAULT SYSDATETIME(),
    IncidentRef     NVARCHAR(50),       -- Ticket number
    Section         NVARCHAR(50),
    MetricName      NVARCHAR(200),
    MetricValue     NVARCHAR(MAX)
);
GO

-- Capture procedure (call with incident reference)
CREATE OR ALTER PROCEDURE dbo.usp_CaptureIncidentData
    @IncidentRef NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Waits
    INSERT INTO dbo.IncidentCapture (IncidentRef, Section, MetricName, MetricValue)
    SELECT @IncidentRef, 'Waits', wait_type, 
        CAST(wait_time_ms AS NVARCHAR) + ' ms (' + CAST(waiting_tasks_count AS NVARCHAR) + ' tasks)'
    FROM sys.dm_os_wait_stats
    WHERE waiting_tasks_count > 0 
    ORDER BY wait_time_ms DESC OFFSET 0 ROWS FETCH NEXT 10 ROWS ONLY;
    
    -- Blocking
    INSERT INTO dbo.IncidentCapture (IncidentRef, Section, MetricName, MetricValue)
    SELECT @IncidentRef, 'Blocking', 
        'Session ' + CAST(session_id AS NVARCHAR) + ' blocked by ' + CAST(blocking_session_id AS NVARCHAR),
        wait_type + ' for ' + CAST(wait_time/1000 AS NVARCHAR) + ' sec'
    FROM sys.dm_exec_requests WHERE blocking_session_id > 0;
    
    -- Memory
    INSERT INTO dbo.IncidentCapture (IncidentRef, Section, MetricName, MetricValue)
    SELECT @IncidentRef, 'Memory', 'Available MB', CAST(available_physical_memory_kb/1024 AS NVARCHAR)
    FROM sys.dm_os_sys_memory;
    
    INSERT INTO dbo.IncidentCapture (IncidentRef, Section, MetricName, MetricValue)
    SELECT @IncidentRef, 'Memory', counter_name, CAST(cntr_value AS NVARCHAR)
    FROM sys.dm_os_performance_counters
    WHERE counter_name IN ('Page life expectancy', 'Memory Grants Pending');
    
    PRINT 'Incident data captured for: ' + @IncidentRef;
END;
GO
