# Investor Data Ingestion API - Executive Summary

## Objective

A secure ASP.NET Core Web API was built to receive investor toll data in JSON format, validate requests, store the raw payload for audit purposes, and load parsed records into a structured SQL Server table for reporting and downstream use.

## Business Flow

1. External system sends JSON payload to the API.
2. API validates the API key from SQL Server.
3. API performs minimal request validation.
4. API stores the full request JSON in a raw log table.
5. API calls a SQL Server stored procedure.
6. SQL parses the JSON and inserts row-level data into the final warehouse table.
7. API updates request status and returns the result.

## Key Features Delivered

- API key based security using database-managed keys
- Raw request logging for audit and traceability
- Stored procedure based JSON parsing in SQL Server
- Final structured warehouse table for reporting use
- Duplicate request protection using `request_id`
- Support for flexible date formats and nullable values
- Structured error handling and status tracking
- Execution time and processing status logging

## Database Components

### `dbo.ApiKeys`
Stores active API keys used for request authentication.

### `dbo.Investor_API_Request_Log`
Stores one raw JSON row per request, including status, error details, and execution time.

### `dbo.WH_Toll_Investor_Data`
Stores final parsed toll investor records in structured tabular format.

### `dbo.usp_Process_Investor_Api_Request_Log`
Stored procedure that parses raw JSON and inserts final rows into the warehouse table.

## Security and Control

- API key required in `x-api-key` header
- Keys maintained in database, not hardcoded in application logic
- Duplicate `request_id` values are blocked at both API and database levels
- Full request payload is retained for traceability and troubleshooting

## Outcome

The solution is production-oriented, maintainable, and aligned with enterprise ingestion practices. It provides secure intake, audit-ready logging, controlled SQL-based parsing, and reliable loading into the final reporting table.

## Current Status

- Development completed
- Build successful
- 0 errors
- 0 warnings
