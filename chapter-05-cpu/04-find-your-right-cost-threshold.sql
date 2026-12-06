-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 5: CPU and Parallelism Configuration
-- Section: Find Your Right Cost Threshold
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Analyze the cost distribution of your cached plans
-- This shows where your workload's plans cluster on the cost scale
SELECT 
    cost_range,
    plan_count,
    CAST(100.0 * plan_count / SUM(plan_count) OVER() AS DECIMAL(5,1)) AS pct_of_plans,
    avg_cpu_ms,
    avg_elapsed_ms
FROM (
    SELECT 
        CASE 
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 5 THEN '0-5 (trivial)'
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 25 THEN '5-25 (low)'
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 50 THEN '25-50 (medium)'
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 100 THEN '50-100 (high)'
            ELSE '100+ (very high)'
        END AS cost_range,
        COUNT(*) AS plan_count,
        AVG(qs.total_worker_time / NULLIF(qs.execution_count, 0)) / 1000 AS avg_cpu_ms,
        AVG(qs.total_elapsed_time / NULLIF(qs.execution_count, 0)) / 1000 AS avg_elapsed_ms
    FROM sys.dm_exec_query_stats qs
    CROSS APPLY sys.dm_exec_query_plan(qs.plan_handle) qp
    WHERE qp.query_plan IS NOT NULL
    GROUP BY 
        CASE 
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 5 THEN '0-5 (trivial)'
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 25 THEN '5-25 (low)'
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 50 THEN '25-50 (medium)'
            WHEN CAST(qp.query_plan AS XML).value(
                'declare namespace p="http://schemas.microsoft.com/sqlserver/2004/07/showplan"; 
                 (//p:StmtSimple/@StatementSubTreeCost)[1]', 'float') < 100 THEN '50-100 (high)'
            ELSE '100+ (very high)'
        END
) x
ORDER BY cost_range;
