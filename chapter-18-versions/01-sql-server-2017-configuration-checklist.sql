-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 18: SQL Server 2016 Through 2022 — Version-Specific Configuration
-- Section: SQL Server 2017 Configuration Checklist
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Enable automatic plan correction (SQL Server 2017+)
ALTER DATABASE [YourDatabase] SET AUTOMATIC_TUNING (FORCE_LAST_GOOD_PLAN = ON);

-- Verify
SELECT name, desired_state_desc, actual_state_desc
FROM sys.database_automatic_tuning_options;
