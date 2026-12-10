using System.Security.Claims;
using EgyptRailways.Application.DTOs.TravelDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

[ApiController]
[Route("api/travel")]
public sealed class TripsController : ControllerBase
{
    private readonly TravelService _travelService;

    public TripsController(TravelService travelService)
    {
        _travelService = travelService;
    }

    /// <summary>Returns the authenticated user's travel home data and upcoming trip suggestions.</summary>
    /// <param name="allFrequentTrips">If true, returns all frequent trips; otherwise, returns only the most recent ones.</param>
    /// <returns>The authenticated user's travel home data and upcoming trip suggestions.</returns>
    /// <response code="200">Returns the authenticated user's travel home data and upcoming trip suggestions.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpGet("home")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<HomeDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Home([FromQuery] bool allFrequentTrips = false)
    {
        return Ok(new ApiResponse<HomeDto>
        {
            Message = "Home data retrieved successfully.",
            Data = await _travelService.GetHomeAsync(GetUserId(), allFrequentTrips)
        });
    }

    /// <summary>Returns the authenticated user's most recent trip for quick booking when available.</summary>
    /// <returns>The authenticated user's most recent trip for quick booking when available.</returns>
    /// <response code="200">Returns the authenticated user's most recent trip for quick booking when available.</response>
    /// <response code="204">If the authenticated user has no recent trips available for quick booking.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpGet("me/quick-book")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<QuickBookDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> QuickBook()
    {
        var result = await _travelService.GetQuickBookAsync(GetUserId());
        return result == null ? NoContent() : Ok(new ApiResponse<QuickBookDto> { Message = "Quick book data retrieved successfully.", Data = result });
    }

    /// <summary>Lists the authenticated user's frequent trips.</summary>
    /// <param name="all">If true, returns all frequent trips; otherwise, returns only the most recent ones.</param>
    /// <returns>A list of the authenticated user's frequent trips.</returns>
    /// <response code="200">Returns a list of the authenticated user's frequent trips.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpGet("me/frequent-trips")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<FrequentTripDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> FrequentTrips([FromQuery] bool all = false)
    {
        return Ok(new ApiResponse<IReadOnlyList<FrequentTripDto>>
        {
            Message = "Frequent trips retrieved successfully.",
            Data = await _travelService.GetFrequentTripsAsync(GetUserId(), all)
        });
    }

    /// <summary>Lists dates with available trips between two stations for the requested month.</summary>
    /// <param name="fromStationId">The ID of the departure station.</param>
    /// <param name="toStationId">The ID of the arrival station.</param>
    /// <param name="month">The month for which to retrieve trip availability (format: YYYY-MM).</param>
    /// <returns>A list of dates with available trips between the specified stations for the requested month.</returns>
    /// <response code="200">Returns a list of dates with available trips between the specified stations for the requested month.</response>
    [HttpGet("trips/availability")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<TripAvailabilityDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> Availability(
        [FromQuery(Name = "from")] Guid fromStationId,
        [FromQuery(Name = "to")] Guid toStationId,
        [FromQuery] string month)
    {
        return Ok(new ApiResponse<IReadOnlyList<TripAvailabilityDto>>
        {
            Message = "Trip availability retrieved successfully.",
            Data = await _travelService.GetAvailabilityAsync(fromStationId, toStationId, month)
        });
    }

    /// <summary>Searches for trips matching the requested route, date, passenger count, and class.</summary>
    /// <param name="fromStationId">The ID of the departure station.</param>
    /// <param name="toStationId">The ID of the arrival station.</param>
    /// <param name="date">The date of the trip.</param>
    /// <param name="passengerCount">The number of passengers (less than or equal to 4).</param>
    /// <param name="carriageClass">The class of the carriage (e.g. Economy, AirConditioned, Vip).</param>
    /// <returns>A list of trips matching the search criteria.</returns>
    /// <response code="200">Returns a list of trips matching the search criteria.</response>
    [HttpGet("trips/search")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<TripDto>>), StatusCodes.Status200OK)]
    public async Task<IActionResult> SearchTrips(
        [FromQuery] Guid fromStationId,
        [FromQuery] Guid toStationId,
        [FromQuery] DateOnly date,
        [FromQuery] int passengerCount,
        [FromQuery(Name = "class")] string? carriageClass)
    {
        return Ok(new ApiResponse<IReadOnlyList<TripDto>>
        {
            Message = "Trips retrieved successfully.",
            Data = await _travelService.SearchTripsAsync(
                fromStationId,
                toStationId,
                date,
                passengerCount,
                carriageClass)
        });
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }
}
