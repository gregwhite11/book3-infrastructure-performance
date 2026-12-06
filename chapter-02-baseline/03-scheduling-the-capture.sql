-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 2: Establishing Your Baseline
-- Section: Scheduling the Capture
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Create SQL Agent job for baseline capture
-- Run this once to set up the schedule
USE msdb;
GO

EXEC sp_add_job 
    @job_name = N'DBA - Baseline Capture',
    @description = N'Captures performance baseline metrics every 15 minutes',
    @category_name = N'Database Maintenance';

EXEC sp_add_jobstep
    @job_name = N'DBA - Baseline Capture',
    @step_name = N'Capture Baseline',
    @subsystem = N'TSQL',
    @command = N'EXEC dbo.usp_CaptureBaseline;',
    @database_name = N'DBAToolkit';  -- Your utility database

EXEC sp_add_schedule
    @schedule_name = N'Every 15 Minutes',
    @freq_type = 4,           -- Daily
    @freq_interval = 1,
    @freq_subday_type = 4,    -- Minutes
    @freq_subday_interval = 15;

EXEC sp_attach_schedule
    @job_name = N'DBA - Baseline Capture',
    @schedule_name = N'Every 15 Minutes';

EXEC sp_add_jobserver
    @job_name = N'DBA - Baseline Capture';
GO
