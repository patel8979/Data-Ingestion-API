USE [Investor_data];
GO

SET NOCOUNT ON;
GO

IF OBJECT_ID('dbo.ApiKeys', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.ApiKeys
    (
        Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        ApiKey VARCHAR(100) NOT NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_ApiKeys_IsActive DEFAULT (1),
        CreatedDate DATETIME NOT NULL CONSTRAINT DF_ApiKeys_CreatedDate DEFAULT (GETDATE())
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.key_constraints
    WHERE [type] = 'UQ'
      AND [name] = 'UQ_ApiKeys_ApiKey'
      AND [parent_object_id] = OBJECT_ID('dbo.ApiKeys')
)
BEGIN
    ALTER TABLE dbo.ApiKeys
    ADD CONSTRAINT UQ_ApiKeys_ApiKey UNIQUE (ApiKey);
END;
GO

IF OBJECT_ID('dbo.Investor_API_Request_Log', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Investor_API_Request_Log
    (
        ID BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        Request_ID VARCHAR(100) NULL,
        Project_Code VARCHAR(50) NULL,
        Source_File_Name VARCHAR(255) NULL,
        Upload_Timestamp DATETIME NULL,
        Total_Records INT NULL,
        Periods_JSON NVARCHAR(MAX) NULL,
        Data_JSON NVARCHAR(MAX) NULL,
        Is_Processed BIT NOT NULL CONSTRAINT DF_Investor_API_Request_Log_Is_Processed DEFAULT (0),
        Parsing_Error NVARCHAR(MAX) NULL,
        API_Execution_Time_MS INT NULL,
        Process_Datetime DATETIME NOT NULL CONSTRAINT DF_Investor_API_Request_Log_Process_Datetime DEFAULT (GETDATE()),
        Status VARCHAR(20) NULL,
        HTTP_Status_Code INT NULL
    );
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM sys.key_constraints
    WHERE [type] = 'UQ'
      AND [name] = 'UQ_Investor_API_Request_Log_Request_ID'
      AND [parent_object_id] = OBJECT_ID('dbo.Investor_API_Request_Log')
)
BEGIN
    ALTER TABLE dbo.Investor_API_Request_Log
    ADD CONSTRAINT UQ_Investor_API_Request_Log_Request_ID UNIQUE (Request_ID);
END;
GO

IF OBJECT_ID('dbo.WH_Toll_Investor_Data', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.WH_Toll_Investor_Data
    (
        Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
        ProjectCode VARCHAR(50) NULL,
        PlazaCode VARCHAR(100) NULL,
        PeriodFlag VARCHAR(20) NULL,
        Period DATE NULL,
        [LineNo] INT NULL,
        ReportingHeaders VARCHAR(200) NULL,
        [Values] VARCHAR(100) NULL
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Process_Investor_Api_Request_Log
    @RequestLogId BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Investor_API_Request_Log
        WHERE ID = @RequestLogId
    )
    BEGIN
        THROW 50001, 'Request log record not found.', 1;
    END;

    INSERT INTO dbo.WH_Toll_Investor_Data
    (
        ProjectCode,
        PlazaCode,
        PeriodFlag,
        Period,
        [LineNo],
        ReportingHeaders,
        [Values]
    )
    SELECT
        JSON_VALUE(j.[value], '$.project_code') AS ProjectCode,
        JSON_VALUE(j.[value], '$.plaza_code') AS PlazaCode,
        JSON_VALUE(j.[value], '$.period_flag') AS PeriodFlag,
        COALESCE(
            TRY_CONVERT(DATE, JSON_VALUE(j.[value], '$.period'), 23),
            TRY_CONVERT(DATE, JSON_VALUE(j.[value], '$.period'), 105),
            TRY_CONVERT(DATE, JSON_VALUE(j.[value], '$.period'))
        ) AS Period,
        TRY_CONVERT(INT, JSON_VALUE(j.[value], '$.line_no')) AS [LineNo],
        JSON_VALUE(j.[value], '$.reporting_header') AS ReportingHeaders,
        JSON_VALUE(j.[value], '$.value') AS [Values]
    FROM dbo.Investor_API_Request_Log l
    CROSS APPLY OPENJSON(l.Data_JSON) j
    WHERE l.ID = @RequestLogId;
END;
GO

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.ApiKeys
    WHERE ApiKey = 'INVESTOR-API-2026-KEY-784512'
)
BEGIN
    INSERT INTO dbo.ApiKeys
    (
        ApiKey,
        IsActive
    )
    VALUES
    (
        'INVESTOR-API-2026-KEY-784512',
        1
    );
END;
GO
