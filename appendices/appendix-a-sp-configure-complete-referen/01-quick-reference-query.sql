-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix A: sp_configure Complete Reference
-- Section: Quick Reference Query
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- View all configuration options
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
GO

-- Display all settings
EXEC sp_configure;
GO

-- View specific setting
EXEC sp_configure 'max degree of parallelism';
GO
