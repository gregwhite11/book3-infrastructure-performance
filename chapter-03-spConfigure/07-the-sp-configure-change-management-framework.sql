-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: The sp_configure Change Management Framework
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Configuration change log table
CREATE TABLE dbo.ConfigChangeLog (
    ChangeID        INT IDENTITY(1,1) PRIMARY KEY,
    ChangeDate      DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    ChangedBy       NVARCHAR(128) NOT NULL DEFAULT SUSER_SNAME(),
    SettingName     NVARCHAR(200) NOT NULL,
    OldValue        SQL_VARIANT NOT NULL,
    NewValue        SQL_VARIANT NOT NULL,
    Reason          NVARCHAR(1000) NOT NULL,
    TicketNumber    NVARCHAR(50),
    RollbackSQL     NVARCHAR(MAX),
    WasSuccessful   BIT DEFAULT 1
);
GO

-- Managed configuration change procedure
CREATE OR ALTER PROCEDURE dbo.usp_ChangeSpConfigure
    @SettingName    NVARCHAR(200),
    @NewValue       INT,
    @Reason         NVARCHAR(1000),
    @TicketNumber   NVARCHAR(50) = NULL,
    @ExecuteChange  BIT = 0  -- Safety: 0 = preview only, 1 = execute
AS
BEGIN
    SET NOCOUNT ON;

    -- Get current values
    DECLARE @OldConfigValue INT, @OldRunValue INT, @IsDynamic BIT;
    
    SELECT 
        @OldConfigValue = CAST(value AS INT),
        @OldRunValue = CAST(value_in_use AS INT),
        @IsDynamic = is_dynamic
    FROM sys.configurations
    WHERE name = @SettingName;

    IF @OldConfigValue IS NULL
    BEGIN
        RAISERROR('Setting "%s" not found in sys.configurations.', 16, 1, @SettingName);
        RETURN;
    END

    -- Build rollback command
    DECLARE @RollbackSQL NVARCHAR(MAX) = 
        'EXEC sp_configure ''' + @SettingName + ''', ' + CAST(@OldRunValue AS NVARCHAR(20)) + '; RECONFIGURE;';

    -- Preview mode
    IF @ExecuteChange = 0
    BEGIN
        SELECT 
            @SettingName AS SettingName,
            @OldRunValue AS CurrentValue,
            @NewValue AS ProposedValue,
            @Reason AS Reason,
            CASE WHEN @IsDynamic = 1 
                THEN 'Immediate (after RECONFIGURE)' 
                ELSE '⚠️ REQUIRES SERVICE RESTART' 
            END AS ChangeType,
            @RollbackSQL AS RollbackCommand,
            'Set @ExecuteChange = 1 to apply' AS [Action];
        RETURN;
    END

    -- Execute the change
    BEGIN TRY
        DECLARE @sql NVARCHAR(500) = 
            'EXEC sp_configure ''' + @SettingName + ''', ' + CAST(@NewValue AS NVARCHAR(20));
        EXEC sp_executesql @sql;
        EXEC('RECONFIGURE');

        -- Log the change
        INSERT INTO dbo.ConfigChangeLog 
            (SettingName, OldValue, NewValue, Reason, TicketNumber, RollbackSQL, WasSuccessful)
        VALUES 
            (@SettingName, @OldRunValue, @NewValue, @Reason, @TicketNumber, @RollbackSQL, 1);

        -- Confirm
        SELECT 
            @SettingName AS SettingName,
            @OldRunValue AS PreviousValue,
            value_in_use AS NewRunValue,
            CASE WHEN @IsDynamic = 1 THEN '✓ Change applied immediately'
                 ELSE '⚠️ Change saved — restart required to take effect'
            END AS Status,
            @RollbackSQL AS RollbackIfNeeded
        FROM sys.configurations
        WHERE name = @SettingName;
    END TRY
    BEGIN CATCH
        -- Log the failure
        INSERT INTO dbo.ConfigChangeLog 
            (SettingName, OldValue, NewValue, Reason, TicketNumber, RollbackSQL, WasSuccessful)
        VALUES 
            (@SettingName, @OldRunValue, @NewValue, 
             @Reason + ' [FAILED: ' + ERROR_MESSAGE() + ']', 
             @TicketNumber, @RollbackSQL, 0);
        THROW;
    END CATCH
END;
GO
