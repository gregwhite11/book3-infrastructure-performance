-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: min server memory (MB) — The Forgotten Partner
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Determine if min server memory should be set
SELECT 
    CASE 
        WHEN (SELECT COUNT(*) FROM sys.dm_os_schedulers 
              WHERE parent_node_id < 64) > 0  -- Not a single-instance check, but context
         AND EXISTS (SELECT 1 FROM sys.configurations 
                     WHERE name = 'max server memory (MB)' 
                     AND value_in_use < 2147483647)
        THEN 'max server memory is set. Evaluate need for min server memory:'
        ELSE '⚠️ Set max server memory FIRST before considering min server memory.'
    END AS prerequisite_check,
    -- Current settings
    (SELECT value_in_use FROM sys.configurations 
     WHERE name = 'max server memory (MB)') AS max_mem_mb,
    (SELECT value_in_use FROM sys.configurations 
     WHERE name = 'min server memory (MB)') AS min_mem_mb,
    -- Recommendation
    'Set min server memory to 50-75% of max server memory on shared servers' AS recommendation,
    'Not needed on dedicated single-instance servers' AS note;
