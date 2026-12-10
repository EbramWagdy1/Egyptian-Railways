using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

[ApiController]
[AllowAnonymous]
[Route("api/health")]
public sealed class HealthController : ControllerBase
{
    private readonly HealthService _healthService;

    public HealthController(HealthService healthService)
    {
        _healthService = healthService;
    }

    /// <summary>Checks the health of the API and its required dependencies.</summary>
    /// <returns>A message indicating the health status of the API.</returns>
    /// <response code="200">The API is healthy.</response>
    /// <response code="503">The API is unhealthy.</response>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<string>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetHealth(CancellationToken cancellationToken)
    {
        var isHealthy = await _healthService.IsHealthyAsync(cancellationToken);
        return isHealthy
            ? Ok(new ApiResponse<string> { Message = "API is healthy.", Data = "Healthy" })
            : StatusCode(StatusCodes.Status503ServiceUnavailable, new ApiResponse<string> { Message = "API is unhealthy.", Data = "Unhealthy" });
    }
}
