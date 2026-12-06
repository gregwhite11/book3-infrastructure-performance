-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix A: sp_configure Complete Reference
-- Section: Configuration Change Template
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Template for changing any sp_configure setting
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
GO

EXEC sp_configure '[setting_name]', [new_value];
RECONFIGURE WITH OVERRIDE;  -- Use WITH OVERRIDE carefully
GO

-- Verify change
EXEC sp_configure '[setting_name]';
GO
