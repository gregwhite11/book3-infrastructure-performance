-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 8: Operating System Configuration for SQL Server
-- Section: Virtualization Configuration
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Detect if running on a VM and check key indicators
SELECT 
    virtual_machine_type_desc AS vm_platform,
    CASE virtual_machine_type_desc
        WHEN 'NONE' THEN '📌 Physical server'
        WHEN 'HYPERVISOR' THEN '⚙️ Virtual machine detected'
        ELSE '⚙️ VM type: ' + virtual_machine_type_desc
    END AS platform_status,
    cpu_count AS logical_cpus,
    hyperthread_ratio,
    physical_memory_kb / 1024 / 1024 AS total_ram_gb,
    (SELECT COUNT(DISTINCT parent_node_id) FROM sys.dm_os_schedulers 
     WHERE status = 'VISIBLE ONLINE' AND parent_node_id < 64) AS numa_nodes,
    -- Check for memory pressure indicators that suggest VM ballooning
    (SELECT process_physical_memory_low FROM sys.dm_os_process_memory) AS os_memory_pressure,
    (SELECT system_memory_state_desc FROM sys.dm_os_sys_memory) AS memory_state
FROM sys.dm_os_sys_info;
