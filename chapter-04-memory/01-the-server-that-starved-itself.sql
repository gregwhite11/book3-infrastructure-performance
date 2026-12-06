-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 4: Memory Configuration — The Settings That Make or Break Performance
-- Section: The Server That Starved Itself
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- The first query I ran
SELECT 
    physical_memory_in_use_kb / 1024 AS sql_memory_used_mb,
    locked_page_allocations_kb / 1024 AS locked_pages_mb,
    total_virtual_address_space_kb / 1024 AS virtual_address_mb,
    process_physical_memory_low AS memory_pressure_low,
    process_virtual_memory_low AS virtual_memory_low
FROM sys.dm_os_process_memory;
