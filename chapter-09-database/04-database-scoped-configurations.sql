-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Database Scoped Configurations
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Audit database scoped configurations across all databases
-- Run as sysadmin to see all databases
DECLARE @sql NVARCHAR(MAX) = '';

SELECT @sql = @sql + '
SELECT ''' + name + ''' AS database_name, name AS setting, value, value_for_secondary
FROM ' + QUOTENAME(name) + '.sys.database_scoped_configurations
WHERE name IN (''MAXDOP'', ''LEGACY_CARDINALITY_ESTIMATION'', ''PARAMETER_SNIFFING'',
               ''QUERY_OPTIMIZER_HOTFIXES'', ''LAST_QUERY_PLAN_STATS'',
               ''ELEVATE_ONLINE'', ''ELEVATE_RESUMABLE'')
UNION ALL'
FROM sys.databases
WHERE database_id > 4 AND state_desc = 'ONLINE';

-- Remove trailing UNION ALL and execute
SET @sql = LEFT(@sql, LEN(@sql) - 10);
EXEC sp_executesql @sql;
