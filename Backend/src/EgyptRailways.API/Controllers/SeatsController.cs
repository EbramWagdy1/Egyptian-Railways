using System.Security.Claims;
using EgyptRailways.API.Hubs;
using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Application.DTOs.TravelDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;

namespace EgyptRailways.API.Controllers;

[ApiController]
[Route("api/travel")]
public sealed class SeatsController : ControllerBase
{
    private readonly TravelService _travelService;
    private readonly TicketService _ticketService;
    private readonly IHubContext<SeatsHub> _seatsHub;
    private readonly IHubContext<NotificationsHub> _notificationsHub;

    public SeatsController(
        TravelService travelService,
        TicketService ticketService,
        IHubContext<SeatsHub> seatsHub,
        IHubContext<NotificationsHub> notificationsHub)
    {
        _travelService = travelService;
        _ticketService = ticketService;
        _seatsHub = seatsHub;
        _notificationsHub = notificationsHub;
    }

    /// <summary>Lists the carriages available for the selected trip and travel segment.</summary>
    /// <param name="tripRunId">The trip run identifier.</param>
    /// <param name="from">The departure station identifier.</param>
    /// <param name="to">The arrival station identifier.</param>
    /// <returns>An IActionResult containing the list of carriages.</returns>
    /// <response code="200">Carriages retrieved successfully.</response>
    /// <response code="400">Invalid request data.</response>
    [HttpGet("trip-runs/{tripRunId:guid}/carriages")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<CarriageDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Carriages(
        Guid tripRunId,
        [FromQuery] Guid from,
        [FromQuery] Guid to)
    {
        return Ok(new ApiResponse<IReadOnlyList<CarriageDto>>
        {
            Message = "Carriages retrieved successfully.",
            Data = await _travelService.GetCarriagesAsync(tripRunId, from, to)
        });
    }

    /// <summary>Lists seats in a carriage and indicates their availability for the selected segment.</summary>
    /// <param name="tripRunId">The trip run identifier.</param>
    /// <param name="carriageNumber">The carriage number.</param>
    /// <param name="from">The departure station identifier.</param>
    /// <param name="to">The arrival station identifier.</param>
    /// <returns>An IActionResult containing the list of seats.</returns>
    /// <response code="200">Seats retrieved successfully.</response>
    /// <response code="400">Invalid request data.</response>
    [HttpGet("trip-runs/{tripRunId:guid}/carriages/{carriageNumber:int}/seats")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<SeatDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Seats(
        Guid tripRunId,
        int carriageNumber,
        [FromQuery] Guid from,
        [FromQuery] Guid to)
    {
        var userId = TryGetUserId();
        return Ok(new ApiResponse<IReadOnlyList<SeatDto>>
        {
            Message = "Seats retrieved successfully.",
            Data = await _travelService.GetSeatsAsync(tripRunId, carriageNumber, from, to, userId)
        });
    }

    /// <summary>Temporarily holds selected seats while the caller completes a booking.</summary>
    /// <param name="tripRunId">The trip run identifier.</param>
    /// <param name="request">The request containing the seat identifiers and travel segment.</param>
    /// <returns>An IActionResult containing the list of held seats.</returns>
    /// <response code="201">Seat holds created successfully.</response>
    /// <response code="400">Invalid request data.</response>
    [HttpPost("trip-runs/{tripRunId:guid}/seat-holds")]
    [Authorize(Roles = "Passenger,Cashier")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<SeatHoldDto>>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> CreateSeatHolds(Guid tripRunId, [FromBody] CreateSeatHoldsRequest request)
    {
        if (request == null)
            throw new TravelException(400, "ValidationError", "Seat selection is required.");
        var holds = await _travelService.CreateSeatHoldsAsync(
            GetUserId(), tripRunId, request.SeatIds, request.FromStationId, request.ToStationId);
        foreach (var hold in holds)
        {
            await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(tripRunId)).SendAsync("SeatStateChanged", new
            {
                seatId = hold.SeatId,
                carriageNumber = hold.CarriageNumber,
                state = "Held"
            });
        }

        return StatusCode(StatusCodes.Status201Created, new ApiResponse<IReadOnlyList<SeatHoldDto>> { Message = "Seat holds created successfully.", Data = holds });
    }

    /// <summary>Releases a held seat and notifies clients that it is available again.</summary>
    /// <param name="tripRunId">The trip run identifier.</param>
    /// <param name="holdId">The seat hold identifier.</param>
    /// <returns>An IActionResult indicating the result of the operation.</returns>
    /// <response code="204">Seat hold deleted successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user is not authorized to delete the seat hold.</response>
    [HttpDelete("trip-runs/{tripRunId:guid}/seat-holds/{holdId:guid}")]
    [Authorize(Roles = "Passenger,Cashier")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> DeleteSeatHold(Guid tripRunId, Guid holdId)
    {
        var seat = await _travelService.DeleteSeatHoldAsync(GetUserId(), tripRunId, holdId);
        await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(tripRunId)).SendAsync("SeatStateChanged", new
        {
            seatId = seat.SeatId,
            carriageNumber = seat.CarriageNumber,
            state = "Available"
        });
        await PublishNotificationsAsync(await _ticketService.NotifySeatAvailableAsync(tripRunId));
        return NoContent();
    }

    private Guid GetUserId() => TryGetUserId() ??
        throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");

    private Guid? TryGetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        return Guid.TryParse(value, out var userId) ? userId : null;
    }

    private async Task PublishNotificationsAsync(IReadOnlyList<NotificationDto> notifications)
    {
        foreach (var notification in notifications)
        {
            await _notificationsHub.Clients.Group(NotificationsHub.GetUserGroup(notification.UserId))
                .SendAsync("NotificationReceived", new
                {
                    notification.Id,
                    notification.Type,
                    notification.Title,
                    notification.Body,
                    notification.TicketId,
                    notification.TripRunId
                });
        }
    }
}

public sealed record CreateSeatHoldsRequest(
    IReadOnlyList<Guid> SeatIds,
    Guid FromStationId,
    Guid ToStationId);
