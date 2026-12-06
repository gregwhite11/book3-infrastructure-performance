-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 18: SQL Server 2016 Through 2022 — Version-Specific Configuration
-- Section: SQL Server 2019 Configuration Checklist
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Enable memory-optimized TempDB metadata (2019+)
-- Requires server restart
ALTER SERVER CONFIGURATION SET MEMORY_OPTIMIZED TEMPDB_METADATA = ON;

-- Verify
SELECT SERVERPROPERTY('IsTempdbMetadataMemoryOptimized') AS tempdb_memory_optimized;

-- Enable Accelerated Database Recovery
ALTER DATABASE [YourDatabase] SET ACCELERATED_DATABASE_RECOVERY = ON;
