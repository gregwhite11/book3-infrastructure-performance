-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: The Dedicated Administrator Connection (DAC)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check and enable DAC
SELECT 
    name, 
    value_in_use,
    CASE 
        WHEN value_in_use = 1 THEN '🟢 DAC enabled — emergency access available'
        ELSE '🔴 DAC DISABLED — no emergency backdoor!'
    END AS assessment
FROM sys.configurations
WHERE name = 'remote admin connection';

-- Enable if not already on
EXEC sp_configure 'remote admin connection', 1;
RECONFIGURE;
