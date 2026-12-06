-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 9: Database-Level Settings That Impact Performance
-- Section: Query Store Configuration
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Optimal Query Store configuration for production databases
ALTER DATABASE [YourDatabase] SET QUERY_STORE = ON;
ALTER DATABASE [YourDatabase] SET QUERY_STORE (
    OPERATION_MODE = READ_WRITE,
    CLEANUP_POLICY = (STALE_QUERY_THRESHOLD_DAYS = 30),
    DATA_FLUSH_INTERVAL_SECONDS = 900,
    INTERVAL_LENGTH_MINUTES = 30,
    MAX_STORAGE_SIZE_MB = 1024,
    QUERY_CAPTURE_MODE = AUTO,          -- Not ALL — reduces overhead
    SIZE_BASED_CLEANUP_MODE = AUTO,
    MAX_PLANS_PER_QUERY = 200,
    WAIT_STATS_CAPTURE_MODE = ON        -- 2017+
);
