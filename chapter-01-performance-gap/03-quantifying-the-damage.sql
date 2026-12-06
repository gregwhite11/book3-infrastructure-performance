-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: Quantifying the Damage
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Detect if the OS is under memory pressure right now
SELECT 
    total_physical_memory_kb / 1024 AS total_memory_mb,
    available_physical_memory_kb / 1024 AS available_memory_mb,
    system_memory_state_desc,
    CASE 
        WHEN available_physical_memory_kb < total_physical_memory_kb * 0.05
        THEN '🔴 CRITICAL: Less than 5% free - likely paging'
        WHEN available_physical_memory_kb < total_physical_memory_kb * 0.10
        THEN '🟡 WARNING: Less than 10% free - monitor closely'
        ELSE '🟢 HEALTHY: Adequate free memory'
    END AS assessment
FROM sys.dm_os_sys_memory;
