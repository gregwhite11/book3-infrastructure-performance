-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 19: Security Configuration and Its Performance Impact
-- Section: Authentication Overhead
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Permission chain complexity analysis
-- Deeply nested role hierarchies add permission checking overhead
WITH RoleMembership AS (
    SELECT 
        dp.name AS member_name,
        dp2.name AS role_name,
        1 AS depth
    FROM sys.database_role_members rm
    JOIN sys.database_principals dp ON rm.member_principal_id = dp.principal_id
    JOIN sys.database_principals dp2 ON rm.role_principal_id = dp2.principal_id
    
    UNION ALL
    
    SELECT 
        r.member_name,
        dp2.name,
        r.depth + 1
    FROM RoleMembership r
    JOIN sys.database_role_members rm ON rm.member_principal_id = 
        (SELECT principal_id FROM sys.database_principals WHERE name = r.role_name)
    JOIN sys.database_principals dp2 ON rm.role_principal_id = dp2.principal_id
    WHERE r.depth < 10
)
SELECT member_name, MAX(depth) AS max_nesting_depth,
    COUNT(DISTINCT role_name) AS total_roles,
    CASE WHEN MAX(depth) > 5 THEN '🟡 Deep nesting — consider simplifying'
         ELSE '🟢 Reasonable depth' END AS assessment
FROM RoleMembership
GROUP BY member_name
ORDER BY MAX(depth) DESC;
