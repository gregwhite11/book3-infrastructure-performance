-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: Configuration Scorecard: Network, Security, and Misc
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 7

-- Check: DAC enabled
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 'Security', 'Dedicated Admin Connection (DAC)',
    CAST(value_in_use AS NVARCHAR(10)), '1',
    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'R' END,
    CASE WHEN value_in_use = 1 THEN 'DAC enabled. Emergency access available.'
         ELSE 'DAC DISABLED. No emergency backdoor if server locks up.' END,
    CASE WHEN value_in_use = 0 
        THEN 'EXEC sp_configure ''remote admin connection'', 1; RECONFIGURE;' END,
    'Ch07'
FROM sys.configurations WHERE name = 'remote admin connection';

-- Check: Blocked process threshold
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, RemediationSQL, ChapterRef)
SELECT 'Security', 'Blocked Process Threshold',
    CAST(value_in_use AS NVARCHAR(10)) + ' seconds', '5-10 seconds',
    CASE WHEN value_in_use BETWEEN 5 AND 10 THEN 'G'
         WHEN value_in_use > 10 AND value_in_use > 0 THEN 'Y'
         ELSE 'R' END,
    CASE WHEN value_in_use = 0 THEN 'Blocking detection disabled. Invisible until user impact.'
         WHEN value_in_use BETWEEN 5 AND 10 THEN 'Good threshold for blocking detection.'
         ELSE 'Threshold set but review value for your workload.' END,
    CASE WHEN value_in_use = 0 
        THEN 'EXEC sp_configure ''blocked process threshold (s)'', 5; RECONFIGURE;' END,
    'Ch07'
FROM sys.configurations WHERE name = 'blocked process threshold (s)';

-- Check: xp_cmdshell
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 'Security', 'xp_cmdshell',
    CAST(value_in_use AS NVARCHAR(10)), '0 (disabled)',
    CASE WHEN value_in_use = 0 THEN 'G' ELSE 'R' END,
    CASE WHEN value_in_use = 0 THEN 'Disabled. Secure.'
         ELSE 'ENABLED. OS command execution from T-SQL. Investigate and disable.' END,
    'Ch07'
FROM sys.configurations WHERE name = 'xp_cmdshell';

-- Check: Default trace
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 'Security', 'Default Trace Enabled',
    CAST(value_in_use AS NVARCHAR(10)), '1',
    CASE WHEN value_in_use = 1 THEN 'G' ELSE 'R' END,
    CASE WHEN value_in_use = 1 THEN 'Default trace active. Built-in audit trail available.'
         ELSE 'Default trace disabled. No built-in audit trail.' END,
    'Ch07'
FROM sys.configurations WHERE name = 'default trace enabled';

-- Check: Authentication type
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 'Security', 'Authentication Scheme',
    auth_scheme, 'KERBEROS',
    CASE WHEN auth_scheme = 'KERBEROS' THEN 'G'
         WHEN auth_scheme = 'NTLM' THEN 'Y'
         ELSE 'Y' END,
    CASE WHEN auth_scheme = 'KERBEROS' THEN 'Kerberos active. Delegation supported.'
         WHEN auth_scheme = 'NTLM' THEN 'NTLM fallback. SPNs may be missing. Linked server delegation will fail.'
         ELSE 'Review authentication configuration.' END,
    'Ch07'
FROM sys.dm_exec_connections WHERE session_id = @@SPID;
