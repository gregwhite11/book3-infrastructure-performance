-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: The Security Configuration Audit
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Complete security-related sp_configure audit
SELECT 
    name,
    value_in_use AS current_value,
    CASE name
        WHEN 'clr enabled' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled (secure)' ELSE '🟡 Enabled — verify assemblies are trusted' END
        WHEN 'clr strict security' THEN 
            CASE WHEN value_in_use = 1 THEN '🟢 Strict mode (2017+)' ELSE '🔴 Strict mode off — security risk' END
        WHEN 'cross db ownership chaining' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled (secure)' ELSE '🟡 Enabled — cross-database access risk' END
        WHEN 'Database Mail XPs' THEN 
            CASE WHEN value_in_use = 1 THEN '🟢 Enabled (required for alerting)' ELSE '🟡 Disabled — no email alerting' END
        WHEN 'external scripts enabled' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled' ELSE '📌 Enabled — R/Python/Java active' END
        WHEN 'Ole Automation Procedures' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled (secure)' ELSE '🟡 Enabled — legacy, review necessity' END
        WHEN 'remote admin connection' THEN 
            CASE WHEN value_in_use = 1 THEN '🟢 DAC enabled' ELSE '🔴 DAC disabled — enable immediately' END
        WHEN 'remote access' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled (deprecated)' ELSE '🟡 Enabled — deprecated feature' END
        WHEN 'scan for startup procs' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled' ELSE '📌 Enabled — verify startup procs are legitimate' END
        WHEN 'show advanced options' THEN 
            CASE WHEN value_in_use = 1 THEN '🟢 Visible' ELSE '🔴 Hidden — enable for auditing' END
        WHEN 'xp_cmdshell' THEN 
            CASE WHEN value_in_use = 0 THEN '🟢 Disabled (secure)' ELSE '🔴 ENABLED — security risk, disable if possible' END
        ELSE '📌 Review'
    END AS assessment,
    description
FROM sys.configurations
WHERE name IN (
    'clr enabled', 'clr strict security', 'cross db ownership chaining',
    'Database Mail XPs', 'external scripts enabled', 'Ole Automation Procedures',
    'remote admin connection', 'remote access', 'scan for startup procs',
    'show advanced options', 'xp_cmdshell'
)
ORDER BY name;
