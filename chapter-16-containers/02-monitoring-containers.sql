-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 16: SQL Server in Containers and Kubernetes
-- Section: Monitoring Containers
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Container-aware diagnostics
-- Verify what SQL Server sees vs what the container provides
SELECT 
    cpu_count AS visible_cpus,
    physical_memory_kb / 1024 / 1024 AS visible_ram_gb,
    virtual_machine_type_desc AS platform,
    (SELECT value_in_use FROM sys.configurations 
     WHERE name = 'max server memory (MB)') AS max_mem_mb,
    '📌 In containers, these values reflect container limits, not host resources' AS note
FROM sys.dm_os_sys_info;
