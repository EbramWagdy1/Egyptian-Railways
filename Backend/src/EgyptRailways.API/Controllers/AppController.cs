using EgyptRailways.Application.DTOs.SupportDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

[ApiController]
[AllowAnonymous]
[Route("api/app")]
public sealed class AppController : ControllerBase
{
    private readonly SupportService _supportService;
    private readonly IConfiguration _configuration;

    public AppController(SupportService supportService, IConfiguration configuration)
    {
        _supportService = supportService;
        _configuration = configuration;
    }

    /// <summary>
    /// Retrieves the application configuration, including maintenance mode status and other relevant settings.
    /// </summary>
    /// <returns>The application configuration.</returns>
    /// <exception cref="TravelException">Thrown when the application is under maintenance.</exception>
    /// <response code="200">The application configuration was retrieved successfully.</response>
    /// <response code="503">The application is under maintenance.</response>
    [HttpGet("config")]
    [ProducesResponseType(typeof(ApiResponse<AppConfigDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status503ServiceUnavailable)]
    public IActionResult Config()
    {
        var config = _supportService.GetAppConfig(_configuration);
        if (config.Maintenance)
            throw new TravelException(503, "MaintenanceMode", "The application is under maintenance.");
        return Ok(new ApiResponse<AppConfigDto> { Message = "Application configuration retrieved successfully.", Data = config });
    }
}
