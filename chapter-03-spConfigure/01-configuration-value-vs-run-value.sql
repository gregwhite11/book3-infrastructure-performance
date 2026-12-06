-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: Configuration Value vs Run Value
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- See both values for all settings
-- Look for rows where value != value_in_use — those have pending changes
SELECT 
    name,
    value AS configured_value,
    value_in_use AS running_value,
    CASE 
        WHEN value != value_in_use 
        THEN '⚠️ PENDING CHANGE — restart or RECONFIGURE needed'
        ELSE '✓ In sync'
    END AS status,
    description
FROM sys.configurations
ORDER BY name;
