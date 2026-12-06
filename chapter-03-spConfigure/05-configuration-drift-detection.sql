-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: Configuration Drift Detection
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Detect configuration drift between current state and a gold standard
-- First, define your gold standard (run once, then maintain)
CREATE TABLE dbo.GoldStandardConfig (
    SettingName     NVARCHAR(200) PRIMARY KEY,
    ExpectedValue   SQL_VARIANT NOT NULL,
    Tolerance       NVARCHAR(50),   -- 'exact', 'minimum', 'maximum', 'range'
    Notes           NVARCHAR(500)
);
GO

-- Populate with your standards (customize for your environment)
INSERT INTO dbo.GoldStandardConfig (SettingName, ExpectedValue, Tolerance, Notes)
VALUES
    ('max degree of parallelism', 4, 'exact', 'OLTP standard — adjust for DW'),
    ('cost threshold for parallelism', 50, 'minimum', 'Raise from default 5'),
    ('max server memory (MB)', 0, 'custom', 'Calculated per server — see Ch 4'),
    ('optimize for ad hoc workloads', 1, 'exact', 'Always enable'),
    ('remote admin connection', 1, 'exact', 'DAC must be enabled'),
    ('backup compression default', 1, 'exact', 'Always compress backups'),
    ('blocked process threshold (s)', 5, 'minimum', 'Alert on blocks > 5 seconds'),
    ('Database Mail XPs', 1, 'exact', 'Required for alerting');
GO

-- Run drift detection
SELECT 
    g.SettingName,
    g.ExpectedValue,
    c.value_in_use AS ActualValue,
    CASE 
        WHEN g.Tolerance = 'exact' AND c.value_in_use != g.ExpectedValue 
            THEN '🔴 DRIFT: Expected ' + CAST(g.ExpectedValue AS NVARCHAR(50)) 
                 + ', found ' + CAST(c.value_in_use AS NVARCHAR(50))
        WHEN g.Tolerance = 'minimum' AND c.value_in_use < g.ExpectedValue 
            THEN '🔴 DRIFT: Below minimum of ' + CAST(g.ExpectedValue AS NVARCHAR(50))
        ELSE '🟢 Compliant'
    END AS DriftStatus,
    g.Notes
FROM dbo.GoldStandardConfig g
JOIN sys.configurations c ON c.name = g.SettingName
ORDER BY 
    CASE 
        WHEN c.value_in_use != g.ExpectedValue THEN 0  -- Drifted first
        ELSE 1
    END,
    g.SettingName;
