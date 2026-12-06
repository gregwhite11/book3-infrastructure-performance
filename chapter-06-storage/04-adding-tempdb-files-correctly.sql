-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 6: Storage, TempDB, and I/O Configuration
-- Section: Adding TempDB Files Correctly
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Add TempDB data files with equal sizing
-- Adjust path and size for your environment
-- Files should be on a dedicated volume where possible

-- Step 1: Determine current file size for consistency
DECLARE @CurrentSizeMB INT;
SELECT @CurrentSizeMB = size * 8 / 1024 
FROM tempdb.sys.database_files WHERE file_id = 1;

-- Step 2: Add files matching existing size
-- Example: Adding files to bring total to 8 (adjust quantity as needed)
ALTER DATABASE [tempdb] ADD FILE (
    NAME = N'tempdev2', FILENAME = N'T:\TempDB\tempdev2.ndf',
    SIZE = @CurrentSizeMB, FILEGROWTH = 512MB);
ALTER DATABASE [tempdb] ADD FILE (
    NAME = N'tempdev3', FILENAME = N'T:\TempDB\tempdev3.ndf',
    SIZE = @CurrentSizeMB, FILEGROWTH = 512MB);
ALTER DATABASE [tempdb] ADD FILE (
    NAME = N'tempdev4', FILENAME = N'T:\TempDB\tempdev4.ndf',
    SIZE = @CurrentSizeMB, FILEGROWTH = 512MB);

-- Step 3: Verify all files are equal
SELECT file_id, name, size * 8 / 1024 AS size_mb, 
       growth * 8 / 1024 AS growth_mb
FROM tempdb.sys.database_files WHERE type = 0
ORDER BY file_id;
