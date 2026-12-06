-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Trace Flags That Act Like Configuration
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Audit active trace flags
DBCC TRACESTATUS(-1);

-- Check for recommended trace flags
SELECT 
    recommended_flag,
    description,
    CASE 
        WHEN EXISTS (
            SELECT 1 FROM sys.dm_exec_query_profiles -- proxy check for T7412 availability
            WHERE 1=0  -- just testing compilation
        ) THEN 'Available'
        ELSE 'Check manually'
    END AS status_note
FROM (VALUES
    ('3226', 'Suppress backup success messages'),
    ('7412', 'Lightweight profiling (pre-2019)'),
    ('460', 'Readable truncation messages (2019+)')
) AS flags(recommended_flag, description);
