-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Appendix B: Dynamic Management View (DMV) Quick Reference
-- Section: sys.configurations
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Show all configuration settings
SELECT 
    name,
    value AS configured_value,
    value_in_use AS running_value,
    description
FROM sys.configurations
ORDER BY name;
