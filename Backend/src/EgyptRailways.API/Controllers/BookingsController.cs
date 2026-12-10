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
public sealed class BookingsController : ControllerBase
{
    private readonly TravelService _travelService;
    private readonly TicketService _ticketService;
    private readonly IHubContext<SeatsHub> _seatsHub;
    private readonly IHubContext<NotificationsHub> _notificationsHub;

    public BookingsController(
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

    /// <summary>Lists saved passenger profiles for the authenticated passenger.</summary>
    /// <returns>A list of saved passenger profiles.</returns>
    /// <response code="200">Saved passenger profiles retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    [HttpGet("me/passengers")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<SavedPassengerDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> Passengers()
    {
        return Ok(new ApiResponse<IReadOnlyList<SavedPassengerDto>>
        {
            Message = "Saved passenger profiles retrieved successfully.",
            Data = await _travelService.GetPassengersAsync(GetUserId())
        });
    }

    /// <summary>Saves a passenger profile for reuse in future bookings.</summary>
    /// <param name="request">The passenger profile to save.</param>
    /// <returns>The saved passenger profile.</returns>
    /// <response code="201">Passenger profile saved successfully.</response>
    /// <response code="400">The request is invalid.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    [HttpPost("me/passengers")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<SavedPassengerDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> SavePassenger([FromBody] SavePassengerRequest request)
    {
        var passenger = await _travelService.SavePassengerAsync(GetUserId(), request);
        return StatusCode(StatusCodes.Status201Created, new ApiResponse<SavedPassengerDto> { Message = "Passenger profile saved successfully.", Data = passenger });
    }

    /// <summary>Returns the current booking terms and conditions.</summary>
    /// <returns>The current booking terms and conditions.</returns>
    /// <response code="200">Booking terms retrieved successfully.</response>
    [HttpGet("rules/booking-terms")]
    [ProducesResponseType(typeof(ApiResponse<BookingTermsDto>), StatusCodes.Status200OK)]
    public IActionResult BookingTerms()
    {
        return Ok(new ApiResponse<BookingTermsDto> { Message = "Booking terms retrieved successfully.", Data = _travelService.GetBookingTerms() });
    }

    /// <summary>Creates a passenger booking and publishes seat-availability updates.</summary>
    /// <param name="idempotencyKey">A unique key to ensure idempotent booking creation.</param>
    /// <param name="request">The booking request details.</param>
    /// <returns>The created booking.</returns>
    /// <response code="201">Booking created successfully.</response>
    /// <response code="400">The request is invalid.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to access this endpoint.</response>
    [HttpPost("bookings")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<BookingDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> CreateBooking(
        [FromHeader(Name = "Idempotency-Key")] string idempotencyKey,
        [FromBody] CreateBookingRequest request)
    {
        var userId = GetUserId();
        BookingDto booking;
        try
        {
            booking = await _travelService.CreateBookingAsync(userId, idempotencyKey, request);
        }
        catch (TravelException)
        {
            if (request?.SeatHoldIds != null)
            {
                var released = await _travelService.ReleaseSeatHoldsAsync(userId, request.TripRunId, request.SeatHoldIds);
                foreach (var hold in released)
                {
                    await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(request.TripRunId)).SendAsync("SeatStateChanged", new
                    {
                        seatId = hold.SeatId,
                        carriageNumber = hold.CarriageNumber,
                        state = "Available"
                    });
                }
                if (released.Count != 0)
                    await PublishNotificationsAsync(await _ticketService.NotifySeatAvailableAsync(request.TripRunId));
            }
            throw;
        }

        foreach (var ticket in booking.Tickets)
        {
            await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(request.TripRunId)).SendAsync("SeatStateChanged", new
            {
                seatId = ticket.SeatId,
                carriageNumber = ticket.CarriageNumber,
                state = "Booked"
            });
        }
        return StatusCode(StatusCodes.Status201Created, new ApiResponse<BookingDto> { Message = "Booking created successfully.", Data = booking });
    }

    /// <summary>Returns a booking owned by the authenticated user.</summary>
    /// <param name="reference">The booking reference number.</param>
    /// <returns>The booking details.</returns>
    /// <response code="200">Booking retrieved successfully.</response>
    /// <response code="401">The caller is not authenticated.</response>
    [HttpGet("bookings/{reference}")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<BookingDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Booking(string reference)
    {
        return Ok(new ApiResponse<BookingDto>
        {
            Message = "Booking retrieved successfully.",
            Data = await _travelService.GetBookingAsync(GetUserId(), reference)
        });
    }

    /// <summary>Suggests a return trip for a booking when a suitable trip is available.</summary>
    /// <param name="reference">The booking reference number.</param>
    /// <returns>A suggested return trip, if available.</returns>
    /// <response code="200">Return trip suggestion retrieved successfully.</response>
    /// <response code="204">No suitable return trip suggestion available.</response>
    /// <response code="401">The caller is not authenticated.</response>
    [HttpGet("bookings/{reference}/return-suggestion")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<ReturnSuggestionDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> ReturnSuggestion(string reference)
    {
        var result = await _travelService.GetReturnSuggestionAsync(GetUserId(), reference);
        return result?.SuggestedTripRunId == null
            ? NoContent()
            : Ok(new ApiResponse<ReturnSuggestionDto> { Message = "Return trip suggestion retrieved successfully.", Data = result });
    }

    /// <summary>Creates a walk-in booking on behalf of a passenger at a cashier counter.</summary>
    /// <param name="request">The booking request details.</param>
    /// <returns>The created booking.</returns>
    /// <response code="201">Walk-in booking created successfully.</response>
    /// <response code="400">The request is invalid.</response>
    /// <response code="401">The caller is not authenticated.</response>
    /// <response code="403">The caller is not authorized to create walk-in bookings.</response>
    [HttpPost("cashier/walk-in-bookings")]
    [Authorize(Roles = "Cashier")]
    [ProducesResponseType(typeof(ApiResponse<BookingDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> CreateWalkInBooking([FromBody] CreateBookingRequest request)
    {
        var staffUserId = GetUserId();
        BookingDto booking;
        try
        {
            booking = await _travelService.CreateCounterBookingAsync(staffUserId, request);
        }
        catch (TravelException)
        {
            if (request?.SeatHoldIds != null)
            {
                var released = await _travelService.ReleaseSeatHoldsAsync(staffUserId, request.TripRunId, request.SeatHoldIds);
                foreach (var hold in released)
                {
                    await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(request.TripRunId)).SendAsync("SeatStateChanged", new
                    {
                        seatId = hold.SeatId,
                        carriageNumber = hold.CarriageNumber,
                        state = "Available"
                    });
                }
                if (released.Count != 0)
                    await PublishNotificationsAsync(await _ticketService.NotifySeatAvailableAsync(request.TripRunId));
            }
            throw;
        }

        foreach (var ticket in booking.Tickets)
        {
            await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(request.TripRunId)).SendAsync("SeatStateChanged", new
            {
                seatId = ticket.SeatId,
                carriageNumber = ticket.CarriageNumber,
                state = "Booked"
            });
        }
        return StatusCode(StatusCodes.Status201Created, new ApiResponse<BookingDto> { Message = "Booking created successfully.", Data = booking });
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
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
