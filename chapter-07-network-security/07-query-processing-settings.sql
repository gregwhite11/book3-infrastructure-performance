-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: Query Processing Settings
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Check query processing settings
SELECT 
    name, value_in_use,
    CASE name
        WHEN 'blocked process threshold (s)' THEN
            CASE WHEN value_in_use = 0 THEN '🔴 Blocking detection disabled'
                 WHEN value_in_use BETWEEN 5 AND 10 THEN '🟢 Good range'
                 ELSE '📌 Review threshold value'
            END
        WHEN 'cursor threshold' THEN
            CASE WHEN value_in_use = -1 THEN '🟢 Default — synchronous cursors'
                 ELSE '📌 Async cursor population enabled at ' + CAST(value_in_use AS VARCHAR)
            END
        WHEN 'default trace enabled' THEN
            CASE WHEN value_in_use = 1 THEN '🟢 Default trace active'
                 ELSE '🔴 Default trace disabled — enable immediately'
            END
        WHEN 'query governor cost limit' THEN
            CASE WHEN value_in_use = 0 THEN '📌 Disabled — no query cost guard'
                 ELSE '🟢 Set to ' + CAST(value_in_use AS VARCHAR) + ' — runaway queries prevented'
            END
    END AS assessment
FROM sys.configurations
WHERE name IN (
    'blocked process threshold (s)', 'cursor threshold',
    'default trace enabled', 'query governor cost limit'
);
