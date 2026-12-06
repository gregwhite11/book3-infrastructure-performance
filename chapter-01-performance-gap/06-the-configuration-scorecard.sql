-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 1: The Infrastructure Performance Gap
-- Section: The Configuration Scorecard
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Configuration Scorecard foundation
-- Each chapter adds checks to this framework
CREATE TABLE dbo.ConfigurationScorecard (
    CheckID         INT IDENTITY(1,1) PRIMARY KEY,
    CheckDate       DATETIME2 DEFAULT SYSDATETIME(),
    Category        NVARCHAR(50) NOT NULL,    -- Memory, CPU, Storage, etc.
    CheckName       NVARCHAR(200) NOT NULL,   -- What was checked
    CurrentValue    NVARCHAR(500),            -- What was found
    RecommendedValue NVARCHAR(500),           -- What it should be
    Grade           CHAR(1) NOT NULL,         -- G=Green, Y=Yellow, R=Red
    Details         NVARCHAR(MAX),            -- Explanation
    RemediationSQL  NVARCHAR(MAX),            -- Fix command if applicable
    ChapterRef      NVARCHAR(20)              -- Which chapter defined this check
);
GO

-- Index for quick category lookups
CREATE NONCLUSTERED INDEX IX_Scorecard_Category 
ON dbo.ConfigurationScorecard (Category, Grade)
INCLUDE (CheckName, CurrentValue, RecommendedValue);
GO
