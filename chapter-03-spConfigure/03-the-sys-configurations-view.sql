-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: The sys.configurations View
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Complete sp_configure documentation query
-- Run this on any server to get a full picture of its configuration
SELECT 
    configuration_id,
    name,
    value AS configured_value,
    value_in_use AS running_value,
    minimum AS min_allowed,
    maximum AS max_allowed,
    CASE 
        WHEN value != value_in_use THEN '⚠️ PENDING'
        ELSE ''
    END AS pending_change,
    is_dynamic,
    is_advanced,
    description
FROM sys.configurations
ORDER BY name;
