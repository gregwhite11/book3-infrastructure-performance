-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 3: sp_configure — Understanding the Engine Room
-- Section: The sp_configure Change Management Framework
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

EXEC dbo.usp_ChangeSpConfigure 
    @SettingName = 'cost threshold for parallelism',
    @NewValue = 50,
    @Reason = 'Raising from default 5 to reduce unnecessary parallelism per Ch 5 methodology',
    @TicketNumber = 'CHG-001',
    @ExecuteChange = 0;  -- Preview only
