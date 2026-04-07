# Investor Upload API

ASP.NET Core Web API (.NET 8) for receiving investor upload payloads, storing one raw JSON request row, and then calling a SQL Server stored procedure that parses JSON into the final warehouse table.

## Flow

1. API receives JSON.
2. API performs minimal validation.
3. API stores full request JSON in `dbo.Investor_API_Request_Log`.
4. API calls `dbo.usp_Process_Investor_Api_Request_Log`.
5. SQL Server parses `Data_JSON` and inserts rows into `dbo.WH_Toll_Investor_Data`.

## Database objects

- `dbo.ApiKeys`
- `dbo.Investor_API_Request_Log`
- `dbo.WH_Toll_Investor_Data`
- `dbo.usp_Process_Investor_Api_Request_Log`

## Authentication

Pass the API key in the `x-api-key` header.

Sample key inserted by `database.sql`:

`INVESTOR-API-2026-KEY-784512`

## Duplicate protection

- API checks whether equest_id already exists before saving.
- SQL Server also enforces uniqueness on dbo.Investor_API_Request_Log.Request_ID.
- Duplicate requests return 409 Conflict.

## Endpoint

`POST /api/investor/upload`

## Request body

```json
{
  "metadata": {
    "request_id": "INV_UEPL_20260402_001",
    "project_code": "UEPL",
    "source_file_name": "UEPL_Vikravandi_Monthly_31-03-2026.xlsx",
    "upload_timestamp": "2026-04-02T10:30:00",
    "total_records": 2,
    "periods": [
      {
        "period_flag": "Monthly",
        "period": "31-03-2026"
      }
    ]
  },
  "data": [
    {
      "project_code": "UEPL",
      "plaza_code": "Vikravandi",
      "period_flag": "Monthly",
      "period": "2026-03-31",
      "line_no": 3,
      "reporting_header": "Quarter End",
      "value": "30-06-2025"
    }
  ]
}
```

## Final table

`dbo.WH_Toll_Investor_Data`

```sql
CREATE TABLE WH_Toll_Investor_Data (
    Id INT IDENTITY(1,1) PRIMARY KEY,
    ProjectCode VARCHAR(50),
    PlazaCode VARCHAR(100),
    PeriodFlag VARCHAR(20),
    Period DATE,
    LineNo INT,
    ReportingHeader VARCHAR(200),
    Value VARCHAR(100),
    CreatedDate DATETIME DEFAULT GETDATE()
);
```

## Run

1. Run `database.sql` on `Investor_data`.
2. Start the API with `dotnet run`.
3. Call the endpoint with the `x-api-key` header.
4. Verify raw requests and final data:

```sql
SELECT TOP 50 *
FROM dbo.Investor_API_Request_Log
ORDER BY ID DESC;

SELECT TOP 50 *
FROM dbo.WH_Toll_Investor_Data
ORDER BY Id DESC;
```

