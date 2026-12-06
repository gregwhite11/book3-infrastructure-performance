-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 19: Security Configuration and Its Performance Impact
-- Section: SQL Server Audit Performance
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Audit configuration and performance assessment
SELECT 
    a.name AS audit_name,
    a.type_desc AS audit_destination,
    a.queue_delay,
    CASE a.type_desc
        WHEN 'FILE' THEN '🟢 File-based — lowest overhead'
        WHEN 'SECURITY_LOG' THEN '🟡 Security log — moderate overhead, serialized writes'
        WHEN 'APPLICATION_LOG' THEN '🟡 Application log — moderate overhead'
    END AS performance_note,
    CASE WHEN a.queue_delay = 0 
        THEN '🟡 Synchronous audit — every audited operation waits for write'
        ELSE '🟢 Async (queue delay: ' + CAST(a.queue_delay AS VARCHAR) + 'ms)'
    END AS latency_note
FROM sys.server_audits a;
