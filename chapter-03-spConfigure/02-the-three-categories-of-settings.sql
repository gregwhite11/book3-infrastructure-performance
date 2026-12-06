-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: The Three Categories of Settings
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Identify which settings require a restart
-- Settings flagged is_dynamic = 0 require a service restart
SELECT 
    name,
    value AS configured_value,
    value_in_use AS running_value,
    is_dynamic,
    is_advanced,
    CASE 
        WHEN is_dynamic = 1 THEN 'Immediate (after RECONFIGURE)'
        ELSE '🔴 RESTART REQUIRED'
    END AS change_behavior
FROM sys.configurations
ORDER BY is_dynamic, name;
