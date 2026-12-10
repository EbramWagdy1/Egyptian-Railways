using EgyptRailways.Application.DTOs.TravelDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

[ApiController]
[Route("api/travel")]
public sealed class StationsController : ControllerBase
{
    private readonly TravelService _travelService;

    public StationsController(TravelService travelService)
    {
        _travelService = travelService;
    }

    /// <summary>Searches stations and optionally filters them by region or route.</summary>
    /// <param name="search">The search term to filter stations by name.</param>
    /// <param name="region">The region to filter stations by.</param>
    /// <param name="routeFrom">The route ID to filter stations by departure.</param>
    /// <param name="routeTo">The route ID to filter stations by arrival.</param>
    [HttpGet("stations")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<StationDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Stations(
        [FromQuery] string? search,
        [FromQuery] string? region,
        [FromQuery] Guid? routeFrom,
        [FromQuery] Guid? routeTo)
    {
        return Ok(new ApiResponse<IReadOnlyList<StationDto>>
        {
            Message = "Stations retrieved successfully.",
            Data = await _travelService.GetStationsAsync(search, region, routeFrom, routeTo)
        });
    }

    /// <summary>Lists all ticket windows registered at a station.</summary>
    /// <param name="stationId">The ID of the station to retrieve windows for.</param>
    /// <param name="cancellationToken">The token to cancel the request.</param>
    /// <returns>The station's ticket windows, ordered by window number.</returns>
    /// <response code="200">Returns all ticket windows at the specified station.</response>
    /// <response code="404">The station was not found or is inactive.</response>
    [HttpGet("stations/{stationId:guid}/windows")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<TicketWindowDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Windows(Guid stationId, CancellationToken cancellationToken)
    {
        return Ok(new ApiResponse<IReadOnlyList<TicketWindowDto>>
        {
            Message = "Station windows retrieved successfully.",
            Data = await _travelService.GetStationWindowsAsync(stationId, cancellationToken)
        });
    }

    /// <summary>Lists the next scheduled departures from a station.</summary>
    /// <param name="stationId">The ID of the station to retrieve departures for.</param>
    /// <returns>A list of the next scheduled departures.</returns>
    /// <response code="200">Returns a list of the next scheduled departures from the specified station.</response>
    [HttpGet("stations/{stationId:guid}/next-departures")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<NextDepartureDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> NextDepartures(Guid stationId)
    {
        return Ok(new ApiResponse<IReadOnlyList<NextDepartureDto>>
        {
            Message = "Next departures retrieved successfully.",
            Data = await _travelService.GetNextDeparturesAsync(stationId)
        });
    }

    /// <summary>Lists scheduled departures from a station on the requested date.</summary>
    /// <param name="stationId">The ID of the station to retrieve departures for.</param>
    /// <param name="date">The date to retrieve departures for.</param>
    /// <returns>A list of scheduled departures on the requested date.</returns>
    /// <response code="200">Returns a list of scheduled departures from the specified station on the requested date.</response>
    [HttpGet("stations/{stationId:guid}/departures")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<NextDepartureDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Departures(Guid stationId, [FromQuery] DateOnly date)
    {
        return Ok(new ApiResponse<IReadOnlyList<NextDepartureDto>>
        {
            Message = "Scheduled departures retrieved successfully.",
            Data = await _travelService.GetNextDeparturesAsync(stationId, date)
        });
    }
}
