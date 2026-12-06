-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: The $50,000 Query That Wasn’t
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- First thing I ran on the server
EXEC sp_configure 'show advanced options', 1;
RECONFIGURE;
EXEC sp_configure;
