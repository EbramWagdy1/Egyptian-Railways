using System.Security.Claims;
using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using EgyptRailways.API.Hubs;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;

namespace EgyptRailways.API.Controllers;

/// <summary>Cashier ticket lookup, identity verification, activation, and fine settlement endpoints.</summary>
[ApiController]
[Authorize(Roles = "Cashier")]
[Route("api/cashier")]
public sealed class CashierController : ControllerBase
{
    private readonly CashierService _cashierService;
    private readonly AuthService _authService;
    private readonly IHubContext<SeatsHub> _seatsHub;

    public CashierController(
        CashierService cashierService,
        AuthService authService,
        IHubContext<SeatsHub> seatsHub)
    {
        _cashierService = cashierService;
        _authService = authService;
        _seatsHub = seatsHub;
    }

    /// <summary>Returns the cashier's station dashboard and recent activation activity.</summary>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the dashboard data.</returns>
    /// <response code="200">Dashboard retrieved successfully.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    [HttpGet("dashboard")]
    [ProducesResponseType(typeof(ApiResponse<CashierDashboardDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> Dashboard(CancellationToken cancellationToken)
    {
        var dashboard = await _cashierService.GetDashboardAsync(GetUserId(), cancellationToken);
        return Ok(new ApiResponse<CashierDashboardDto> { Message = "Dashboard retrieved successfully.", Data = dashboard });
    }

    /// <summary>Looks up a QR code and records the cashier's scan attempt.</summary>
    /// <param name="request">The request body containing the QR code data.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the scan result.</returns>
    /// <response code="200">QR code scanned successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="404">The QR code was not found.</response>
    /// <response code="409">The QR code has already been used or is invalid.</response>
    /// <response code="422">The QR code is not valid for scanning.</response>
    [HttpPost("scans")]
    [ProducesResponseType(typeof(ApiResponse<CashierScanDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> Scan(
        [FromBody] StaffTicketScanRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _cashierService.ScanAsync(GetUserId(), request, cancellationToken);
        return Ok(new ApiResponse<CashierScanDto> { Message = "QR code scanned successfully.", Data = result });
    }

    /// <summary>Finds all tickets associated with a booking reference.</summary>
    /// <param name="reference">The booking reference to search for.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the list of tickets.</returns>
    /// <response code="200">Tickets retrieved successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="404">No tickets found for the given booking reference.</response>
    [HttpGet("bookings")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<CashierTicketDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> FindBooking(
        [FromQuery] string reference,
        CancellationToken cancellationToken)
    {
        var tickets = await _cashierService.FindBookingsAsync(
            GetUserId(),
            reference,
            cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<CashierTicketDto>> { Message = "Tickets retrieved successfully.", Data = tickets });
    }

    /// <summary>Returns a ticket's details for identity verification before activation.</summary>
    /// <param name="ticketId">The unique identifier of the ticket to retrieve.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the ticket details.</returns>
    /// <response code="200">Ticket retrieved successfully.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="404">The ticket was not found.</response>
    [HttpGet("tickets/{ticketId:guid}")]
    [ProducesResponseType(typeof(ApiResponse<CashierTicketDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> Ticket(Guid ticketId, CancellationToken cancellationToken)
    {
        var ticket = await _cashierService.GetTicketAsync(GetUserId(), ticketId, cancellationToken);
        return Ok(new ApiResponse<CashierTicketDto> { Message = "Ticket retrieved successfully.", Data = ticket });
    }

    /// <summary>Activates a pending ticket after the cashier verifies the passenger's identity.</summary>
    /// <param name="ticketId">The unique identifier of the ticket to activate.</param>
    /// <param name="request">The request body containing the activation details.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the activation result.</returns>
    /// <response code="200">Ticket activated successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="404">The ticket was not found.</response>
    /// <response code="409">The ticket has already been activated or is invalid.</response>
    /// <response code="422">The ticket is not valid for activation.</response>
    [HttpPost("tickets/{ticketId:guid}/activate")]
    [ProducesResponseType(typeof(ApiResponse<TicketActivationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> Activate(
        Guid ticketId,
        [FromBody] ActivateTicketRequest request,
        CancellationToken cancellationToken)
    {
        var activation = await _cashierService.ActivateAsync(
            GetUserId(),
            ticketId,
            request,
            cancellationToken);
        return Ok(new ApiResponse<TicketActivationDto> { Message = "Ticket activated successfully.", Data = activation });
    }

    /// <summary>Cancels a pending booking and records a cash refund against the open shift.</summary>
    /// <param name="reference">The booking reference to cancel.</param>
    /// <param name="request">The request body containing the cancellation details.</param>
    /// <param name="idempotencyKey">An optional idempotency key to prevent duplicate cancellations.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the cancellation result.</returns>
    /// <response code="200">Booking cancelled successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="409">The booking has already been cancelled or is invalid.</response>
    /// <response code="422">The booking is not valid for cancellation.</response>
    [HttpPost("bookings/{reference}/cancel")]
    [ProducesResponseType(typeof(ApiResponse<CashierBookingCancellationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> CancelBooking(
        string reference,
        [FromBody] CancelCashierBookingRequest request,
        [FromHeader(Name = "Idempotency-Key")] string? idempotencyKey,
        CancellationToken cancellationToken)
    {
        var result = await _cashierService.CancelBookingAsync(
            GetUserId(), reference, request, idempotencyKey, cancellationToken);
        foreach (var ticketId in result.ReleasedTicketIds)
        {
            var ticket = await _cashierService.GetReleasedSeatAsync(ticketId, cancellationToken);
            if (ticket != null)
            {
                await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(ticket.TripRunId))
                    .SendAsync("SeatStateChanged", new
                    {
                        seatId = ticket.SeatId,
                        carriageNumber = ticket.CarriageNumber,
                        state = "Available"
                    }, cancellationToken);
            }
        }
        return Ok(new ApiResponse<CashierBookingCancellationDto> { Message = "Booking cancelled successfully.", Data = result });
    }

    /// <summary>Lists cashier transactions in the open shift.</summary>
    /// <param name="status">The transaction status filter (e.g., "All", "Completed", "Pending").</param>
    /// <param name="search">An optional search term to filter transactions.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the list of transactions.</returns>
    /// <response code="200">Transactions retrieved successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="409">Conflict occurred while retrieving transactions.</response>
    [HttpGet("transactions")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<CashierTransactionDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> Transactions(
        [FromQuery] string status = "All",
        [FromQuery] string? search = null,
        CancellationToken cancellationToken = default)
    {
        var transactions = await _cashierService.GetTransactionsAsync(
            GetUserId(), status, search, cancellationToken);
        return Ok(new ApiResponse<IReadOnlyList<CashierTransactionDto>> { Message = "Transactions retrieved successfully.", Data = transactions });
    }

    /// <summary>Returns the cashier's current open shift summary.</summary>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the current shift summary.</returns>
    /// <response code="200">Current shift retrieved successfully.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="409">Conflict occurred while retrieving the current shift.</response>
    [HttpGet("shifts/current")]
    [ProducesResponseType(typeof(ApiResponse<CashierShiftDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> CurrentShift(CancellationToken cancellationToken)
    {
        var shift = await _cashierService.GetCurrentShiftAsync(GetUserId(), cancellationToken);
        return Ok(new ApiResponse<CashierShiftDto> { Message = "Current shift retrieved successfully.", Data = shift });
    }

    /// <summary>Closes the cashier's open shift and records the counted cash.</summary>
    /// <param name="shiftId">The unique identifier of the shift to close.</param>
    /// <param name="request">The request body containing the counted cash amount.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>An IActionResult containing the closed shift summary.</returns>
    /// <response code="200">Shift closed successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user does not have permission to access this resource.</response>
    /// <response code="409">Conflict occurred while closing the shift.</response>
    [HttpPost("shifts/{shiftId:guid}/close")]
    [ProducesResponseType(typeof(ApiResponse<CloseCashierShiftDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    public async Task<IActionResult> CloseShift(
        Guid shiftId,
        [FromBody] CloseCashierShiftRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _cashierService.CloseShiftAsync(
            GetUserId(), shiftId, request, cancellationToken);
        await _authService.LogoutAsync(GetUserId());
        return Ok(new ApiResponse<CloseCashierShiftDto> { Message = "Shift closed successfully.", Data = result });
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }
}
