using IncomingJsonApi.Middleware;
using IncomingJsonApi.Models.Responses;
using Microsoft.AspNetCore.Mvc;
using ApiKeyRepository = IncomingJsonApi.Data.ApiKeyRepository;
using ApiLogRepository = IncomingJsonApi.Data.ApiLogRepository;
using ApiKeyValidationService = IncomingJsonApi.Services.ApiKeyValidationService;
using ApiLoggingService = IncomingJsonApi.Services.ApiLoggingService;
using IApiKeyRepository = IncomingJsonApi.Data.Interfaces.IApiKeyRepository;
using IApiLogRepository = IncomingJsonApi.Data.Interfaces.IApiLogRepository;
using IApiKeyValidationService = IncomingJsonApi.Services.Interfaces.IApiKeyValidationService;
using IApiLoggingService = IncomingJsonApi.Services.Interfaces.IApiLoggingService;
using ISqlConnectionFactory = IncomingJsonApi.Data.Interfaces.ISqlConnectionFactory;
using SqlConnectionFactory = IncomingJsonApi.Data.SqlConnectionFactory;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers()
    .ConfigureApiBehaviorOptions(options =>
    {
        options.InvalidModelStateResponseFactory = context =>
        {
            var errors = context.ModelState
                .Where(entry => entry.Value?.Errors.Count > 0)
                .SelectMany(entry => entry.Value!.Errors.Select(error =>
                    $"{entry.Key}: {(string.IsNullOrWhiteSpace(error.ErrorMessage) ? "Invalid value." : error.ErrorMessage)}"))
                .ToArray();

            return new BadRequestObjectResult(new UploadResponse
            {
                Status = "Failure",
                Message = "Upload failed due to validation error.",
                RequestId = "N/A",
                RecordsReceived = 0,
                RecordsInserted = 0,
                RecordsFailed = 0,
                ErrorDetails = errors
            });
        };
    });

builder.Services.AddSingleton<ISqlConnectionFactory, SqlConnectionFactory>();
builder.Services.AddScoped<IApiKeyRepository, ApiKeyRepository>();
builder.Services.AddScoped<IApiLogRepository, ApiLogRepository>();
builder.Services.AddScoped<IApiKeyValidationService, ApiKeyValidationService>();
builder.Services.AddScoped<IApiLoggingService, ApiLoggingService>();

var app = builder.Build();

app.UseHttpsRedirection();
app.UseMiddleware<RequestLoggingMiddleware>();
app.UseMiddleware<ApiKeyMiddleware>();
app.MapControllers();
app.Run();
