using EgyptRailways.Shared.Helpers;
using EgyptRailways.Application.Services;
using System.Text.Json;

namespace EgyptRailways.API.Middleware
{
    /// <summary>Converts unhandled request-pipeline exceptions into a consistent API error response.</summary>
    public sealed class GlobalExceptionHandlerMiddleware
    {
        private readonly RequestDelegate _next;
        private readonly ILogger<GlobalExceptionHandlerMiddleware> _logger;

        public GlobalExceptionHandlerMiddleware(
            RequestDelegate next,
            ILogger<GlobalExceptionHandlerMiddleware> logger)
        {
            _next = next;
            _logger = logger;
        }

        public async Task InvokeAsync(HttpContext context)
        {
            try
            {
                await _next(context);
            }
            catch (TravelException exception)
            {
                if (context.Response.HasStarted)
                {
                    throw;
                }

                context.Response.Clear();
                context.Response.StatusCode = exception.StatusCode;
                context.Response.ContentType = "application/json";
                var response = new ApiErrorResponse
                {
                    Message = exception.Message,
                    Data = new
                    {
                        code = exception.Code,
                        details = exception.DataPayload
                    }
                };
                await context.Response.WriteAsync(
                    JsonSerializer.Serialize(response),
                    context.RequestAborted);
            }
            catch (Exception exception)
            {
                _logger.LogError(
                    exception,
                    "Unhandled exception while processing request {Method} {Path}. TraceId: {TraceId}",
                    context.Request.Method,
                    context.Request.Path,
                    context.TraceIdentifier);

                if (context.Response.HasStarted)
                {
                    throw;
                }

                context.Response.Clear();
                context.Response.StatusCode = StatusCodes.Status500InternalServerError;
                context.Response.ContentType = "application/json";

                var response = new ApiErrorResponse
                {
                    Message = "An unexpected error occurred. Please try again later."
                };

                await context.Response.WriteAsync(
                    JsonSerializer.Serialize(response),
                    context.RequestAborted);
            }
        }
    }
}
