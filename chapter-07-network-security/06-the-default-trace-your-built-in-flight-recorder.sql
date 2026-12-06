-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 7: Network, Security, and Miscellaneous sp_configure Settings
-- Section: The Default Trace — Your Built-In Flight Recorder
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Extract the most operationally useful events from the default trace
SELECT TOP 100
    te.name AS event_name,
    t.StartTime,
    t.LoginName,
    t.DatabaseName,
    t.TextData,
    t.ApplicationName,
    t.HostName,
    CASE te.name
        WHEN 'Data File Auto Grow' THEN '📈 File growth event'
        WHEN 'Log File Auto Grow' THEN '📈 Log growth event'
        WHEN 'ErrorLog' THEN '❌ Error logged'
        WHEN 'Audit Login Failed' THEN '🔒 Failed login'
        WHEN 'Audit Database Scope GDR Event' THEN '🔐 Permission change'
        WHEN 'Audit Schema Object GDR Event' THEN '🔐 Object permission change'
        WHEN 'Audit Server Alter Trace Event' THEN '⚙️ Trace modified'
        WHEN 'Object:Altered' THEN '📝 Object altered'
        WHEN 'Object:Created' THEN '📝 Object created'
        WHEN 'Object:Deleted' THEN '📝 Object deleted'
        ELSE te.name
    END AS event_category
FROM sys.fn_trace_gettable(
    (SELECT REVERSE(SUBSTRING(REVERSE(path), 
            CHARINDEX('\', REVERSE(path)), 260)) + 'log.trc'
     FROM sys.traces WHERE is_default = 1), DEFAULT) t
JOIN sys.trace_events te ON t.EventClass = te.trace_event_id
WHERE te.name NOT IN ('Audit Login', 'Audit Logout')  -- Filter login noise
ORDER BY t.StartTime DESC;
