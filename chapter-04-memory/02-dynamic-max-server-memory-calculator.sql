-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: Dynamic max server memory Calculator
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Calculate recommended max server memory for this server
-- Adjust the @OtherServicesGB variable for your environment
DECLARE @OtherServicesGB INT = 0;  -- Set if SSIS/SSAS/SSRS on this server

SELECT 
    physical_memory_kb / 1024 / 1024 AS total_ram_gb,
    -- OS Reserve: 4 GB minimum, or 10% for servers > 64 GB
    CASE 
        WHEN physical_memory_kb / 1024 / 1024 <= 16 THEN 2
        WHEN physical_memory_kb / 1024 / 1024 <= 32 THEN 4
        WHEN physical_memory_kb / 1024 / 1024 <= 64 THEN 6
        WHEN physical_memory_kb / 1024 / 1024 <= 128 THEN 8
        WHEN physical_memory_kb / 1024 / 1024 <= 256 THEN 12
        WHEN physical_memory_kb / 1024 / 1024 <= 512 THEN 16
        ELSE physical_memory_kb / 1024 / 1024 / 42  -- ~2.4% for very large servers
    END AS os_reserve_gb,
    @OtherServicesGB AS other_services_gb,
    -- Recommended max server memory
    (physical_memory_kb / 1024 / 1024) 
        - CASE 
            WHEN physical_memory_kb / 1024 / 1024 <= 16 THEN 2
            WHEN physical_memory_kb / 1024 / 1024 <= 32 THEN 4
            WHEN physical_memory_kb / 1024 / 1024 <= 64 THEN 6
            WHEN physical_memory_kb / 1024 / 1024 <= 128 THEN 8
            WHEN physical_memory_kb / 1024 / 1024 <= 256 THEN 12
            WHEN physical_memory_kb / 1024 / 1024 <= 512 THEN 16
            ELSE physical_memory_kb / 1024 / 1024 / 42
          END 
        - @OtherServicesGB AS recommended_max_memory_gb,
    -- Current setting
    (SELECT CAST(value_in_use AS INT) FROM sys.configurations 
     WHERE name = 'max server memory (MB)') AS current_max_memory_mb,
    -- Assessment
    CASE 
        WHEN (SELECT CAST(value_in_use AS BIGINT) FROM sys.configurations 
              WHERE name = 'max server memory (MB)') > 2000000 
        THEN '🔴 CRITICAL: max server memory at default (unlimited)!'
        WHEN (SELECT CAST(value_in_use AS INT) FROM sys.configurations 
              WHERE name = 'max server memory (MB)') > physical_memory_kb / 1024 * 0.95
        THEN '🟡 WARNING: max server memory set too high (>95% of RAM)'
        ELSE '🟢 max server memory is configured'
    END AS assessment
FROM sys.dm_os_sys_info;
