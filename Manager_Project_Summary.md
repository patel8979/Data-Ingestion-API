# Investor Data Ingestion API - Project Summary

## Overview

This API was built in ASP.NET Core Web API using C# and .NET 8 for investor data ingestion from external systems such as Excel VBA or other client applications.

Its purpose is to:
- receive JSON payloads from external systems
- perform minimal API-side validation
- securely validate the API key
- store the full incoming payload in a raw request log table
- call a SQL Server stored procedure for parsing and final data insertion
- load the parsed rows into the final warehouse table for downstream reporting or analytics

## Technology Stack

- Backend: ASP.NET Core Web API (.NET 8, C#)
- Database: SQL Server
- Authentication: API key via HTTP header
- Data processing approach: hybrid model
  - API stores raw JSON
  - SQL stored procedure parses JSON and inserts final records

## Final Request Flow

1. Client sends `POST /api/investor/upload`
2. Client passes API key in header: `x-api-key`
3. API validates the key against `dbo.ApiKeys`
4. API validates the request body structure and required fields
5. API generates or uses `request_id`
6. API checks duplicate `request_id`
7. API stores one raw row in `dbo.Investor_API_Request_Log`
8. API calls stored procedure `dbo.usp_Process_Investor_Api_Request_Log`
9. SQL Server parses `Data_JSON`
10. SQL inserts parsed rows into `dbo.WH_Toll_Investor_Data`
11. API updates request log status as `Processed` or `Failed`
12. API returns structured success or failure response

## Database Objects Created

### 1. `dbo.ApiKeys`
Used for API authentication.

Columns:
- `Id`
- `ApiKey`
- `IsActive`
- `CreatedDate`

Purpose:
- stores valid API keys in database
- allows enabling/disabling keys without code change

### 2. `dbo.Investor_API_Request_Log`
Stores one raw request row for every API call.

Columns:
- `ID`
- `Request_ID`
- `Project_Code`
- `Source_File_Name`
- `Upload_Timestamp`
- `Total_Records`
- `Periods_JSON`
- `Data_JSON`
- `Is_Processed`
- `Parsing_Error`
- `API_Execution_Time_MS`
- `Process_Datetime`
- `Status`
- `HTTP_Status_Code`

Purpose:
- raw audit log of every request
- traceability and debugging
- retry support if needed later
- execution tracking and failure analysis

### 3. `dbo.WH_Toll_Investor_Data`
Final parsed data table for business/reporting use.

Columns:
- `Id`
- `ProjectCode`
- `PlazaCode`
- `PeriodFlag`
- `Period`
- `LineNo`
- `ReportingHeaders`
- `Values`

Purpose:
- stores parsed row-level toll investor data
- acts as the final structured warehouse table

### 4. `dbo.usp_Process_Investor_Api_Request_Log`
Stored procedure used to parse the JSON from `Investor_API_Request_Log` and insert it into `WH_Toll_Investor_Data`.

Purpose:
- shifts JSON parsing into SQL Server
- keeps API logic simple
- supports database-controlled transformation logic

## Features Implemented

### API Key Security
- API key is required in `x-api-key` header
- missing API key returns `401 Unauthorized`
- invalid or inactive API key returns `403 Forbidden`
- API keys are stored in SQL Server instead of hardcoded in code

### Raw JSON Logging
- full request payload is stored before parsing
- metadata and data arrays are preserved in log table
- useful for audit, troubleshooting, and reprocessing

### Stored Procedure Based Parsing
- API does not perform heavy transformation
- SQL Server stored procedure parses the JSON and loads final table
- architecture follows enterprise ingestion pattern

### Duplicate Request Protection
- API checks whether the same `request_id` already exists
- database also enforces uniqueness on `Request_ID`
- duplicate requests return `409 Conflict`
- prevents duplicate data loading

### Validation
- required model fields are validated
- empty `data` array is rejected
- invalid JSON returns `400 Bad Request`
- supports nullable `value`
- supports both date formats:
  - `yyyy-MM-dd`
  - `dd-MM-yyyy`

### Error Handling
- try/catch implemented in controller and service path
- database processing failures return structured error response
- raw log table stores parsing/processing error details

### Performance and Audit Tracking
- API execution time in milliseconds is captured
- request processing status is updated after stored procedure execution
- HTTP status code is stored in request log

## Sample API Endpoint

`POST /api/investor/upload`

Header:
- `x-api-key: INVESTOR-API-2026-KEY-784512`

## Sample Success Scenario

- API receives valid payload
- API key is validated
- request is logged into `Investor_API_Request_Log`
- stored procedure parses JSON
- rows are inserted into `WH_Toll_Investor_Data`
- request log is updated as `Processed`
- API returns `200 OK`

## Sample Failure Scenarios

### 1. Missing API Key
Response: `401 Unauthorized`

### 2. Invalid API Key
Response: `403 Forbidden`

### 3. Invalid JSON / missing required fields
Response: `400 Bad Request`

### 4. Duplicate `request_id`
Response: `409 Conflict`

### 5. Database parsing or stored procedure failure
Response: `500 Internal Server Error`

## Benefits of This Design

- clean separation between API ingestion and SQL parsing
- strong auditability using raw request log table
- secure API access through database-managed API keys
- easy to maintain and extend for future reporting formats
- prevents duplicate ingestion
- suitable for enterprise integration and controlled downstream loading

## Project Files of Interest

- `Program.cs`
- `Controllers/IntakeController.cs`
- `Middleware/ApiKeyMiddleware.cs`
- `Data/ApiKeyRepository.cs`
- `Data/ApiLogRepository.cs`
- `Services/ApiKeyValidationService.cs`
- `Services/ApiLoggingService.cs`
- `database.sql`

## Current Status

The API project has been updated and built successfully.

Build status:
- 0 errors
- 0 warnings

## Talking Points for Management

- The solution supports secure JSON ingestion with database-controlled API keys.
- All incoming requests are captured in raw form for audit and traceability.
- Final business data is loaded through a SQL stored procedure, which simplifies the API and centralizes parsing logic.
- Duplicate request protection is implemented in both API and database layers.
- The solution is production-oriented, maintainable, and aligned with enterprise ingestion practices.
