-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 12: The Systematic Troubleshooting Framework
-- Section: Configuration Scorecard: Troubleshooting Readiness
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Scorecard checks for Chapter 12

-- Check: Do we have a triage script deployed?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 'Readiness', 'Triage Script Available',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'sp_who3') THEN 'Deployed' ELSE 'Not deployed' END,
    'Deployed',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'sp_who3') THEN 'G' ELSE 'Y' END,
    'sp_who3 diagnostic procedure from Chapter 11 should be deployed on all servers.',
    'Ch12';

-- Check: Incident capture framework deployed?
INSERT INTO dbo.ConfigurationScorecard 
    (Category, CheckName, CurrentValue, RecommendedValue, Grade, Details, ChapterRef)
SELECT 'Readiness', 'Incident Capture Framework',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'IncidentCapture') THEN 'Deployed' ELSE 'Not deployed' END,
    'Deployed',
    CASE WHEN EXISTS (SELECT 1 FROM sys.objects WHERE name = 'IncidentCapture') THEN 'G' ELSE 'Y' END,
    'Incident data capture framework enables post-mortem analysis.',
    'Ch12';
