using System.Security.Claims;
using System.Security.Cryptography;
using EgyptRailways.API.Hubs;
using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.DataProtection;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;

namespace EgyptRailways.API.Controllers;

[ApiController]
[Route("api/tickets")]
public sealed class TicketsController : ControllerBase
{
    private readonly TicketService _ticketService;
    private readonly IConfiguration _configuration;
    private readonly ITimeLimitedDataProtector _ticketShareProtector;
    private readonly IHubContext<SeatsHub> _seatsHub;
    private readonly IHubContext<NotificationsHub> _notificationsHub;

    public TicketsController(
        TicketService ticketService,
        IConfiguration configuration,
        IDataProtectionProvider dataProtectionProvider,
        IHubContext<SeatsHub> seatsHub,
        IHubContext<NotificationsHub> notificationsHub)
    {
        _ticketService = ticketService;
        _configuration = configuration;
        _ticketShareProtector = dataProtectionProvider
            .CreateProtector("EgyptRailways.TicketShare.v1")
            .ToTimeLimitedDataProtector();
        _seatsHub = seatsHub;
        _notificationsHub = notificationsHub;
    }

    /// <summary>
    /// Returns a paginated list of bookings for the authenticated user, optionally filtered by status.
    /// </summary>
    /// <param name="status">The status to filter bookings by (optional).</param>
    /// <param name="page">The page number to retrieve (optional).</param>
    /// <param name="pageSize">The number of items per page (optional).</param>
    /// <returns>An ApiResponse containing the paginated list of bookings.</returns>
    [HttpGet("bookings")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<PageDto<BookingSummaryDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Bookings(
        [FromQuery] string status,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        return Ok(new ApiResponse<PageDto<BookingSummaryDto>>
        {
            Message = "Bookings retrieved successfully.",
            Data = await _ticketService.GetBookingsAsync(GetUserId(), status, page, pageSize)
        });
    }

    /// <summary>
    /// Returns a list of fines for the authenticated user, optionally filtered by status.
    /// </summary>
    /// <param name="status">The status to filter fines by (optional, default is "outstanding").</param>
    /// <returns>An ApiResponse containing the list of fines.</returns>
    /// <response code="200">Returns the list of fines.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpGet("me/fines")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<IReadOnlyList<FineDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Fines([FromQuery] string status = "outstanding")
    {
        return Ok(new ApiResponse<IReadOnlyList<FineDto>>
        {
            Message = "Fines retrieved successfully.",
            Data = await _ticketService.GetFinesAsync(GetUserId(), status)
        });
    }

    /// <summary>
    /// Returns the details of a specific ticket for the authenticated user.
    /// </summary>
    /// <param name="ticketId">The unique identifier of the ticket.</param>
    /// <returns>An ApiResponse containing the ticket details.</returns>
    /// <response code="200">Returns the ticket details.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpGet("{ticketId:guid}")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketDetailsDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Ticket(Guid ticketId)
    {
        return Ok(new ApiResponse<TicketDetailsDto>
        {
            Message = "Ticket details retrieved successfully.",
            Data = await _ticketService.GetTicketAsync(GetUserId(), ticketId)
        });
    }

    /// <summary>Returns cancellation eligibility and ticket details for the confirmation screen.</summary>
    [HttpGet("{ticketId:guid}/cancel-preview")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketCancellationPreviewDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> CancellationPreview(
        Guid ticketId,
        CancellationToken cancellationToken)
    {
        var preview = await _ticketService.GetCancellationPreviewAsync(
            GetUserId(),
            ticketId,
            cancellationToken);
        return Ok(new ApiResponse<TicketCancellationPreviewDto> { Message = "Cancellation preview retrieved successfully.", Data = preview });
    }

    /// <summary>Cancels an eligible pending ticket and releases its seat.</summary>
    [HttpPost("{ticketId:guid}/cancel")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketCancellationDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> CancelTicket(
        Guid ticketId,
        CancellationToken cancellationToken)
    {
        var result = await _ticketService.CancelTicketAsync(
            GetUserId(),
            ticketId,
            cancellationToken);

        await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(result.TripRunId))
            .SendAsync("SeatStateChanged", new
            {
                seatId = result.SeatId,
                carriageNumber = result.CarriageNumber,
                state = "Available"
            }, cancellationToken);
        await PublishNotificationsAsync(result.Notifications, cancellationToken);

        return Ok(new ApiResponse<TicketCancellationDto> { Message = "Ticket cancelled successfully.", Data = result.Cancellation });
    }

    /// <summary>
    /// Returns the rating for a specific ticket for the authenticated user.
    /// </summary>
    /// <param name="ticketId">The unique identifier of the ticket.</param>
    /// <returns>An ApiResponse containing the ticket rating.</returns>
    /// <response code="200">Returns the ticket rating.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpGet("{ticketId:guid}/rating")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketRatingDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Rating(Guid ticketId)
    {
        return Ok(new ApiResponse<TicketRatingDto>
        {
            Message = "Ticket rating retrieved successfully.",
            Data = await _ticketService.GetRatingAsync(GetUserId(), ticketId)
        });
    }

    /// <summary>Submits a rating for a completed ticket and awards loyalty points.</summary>
    /// <param name="ticketId">The unique identifier of the completed ticket.</param>
    /// <param name="request">The star score, selected tags, and optional comment.</param>
    /// <returns>The saved rating and points awarded.</returns>
    [HttpPost("{ticketId:guid}/rating")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketRatingSubmissionDto>), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status409Conflict)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status422UnprocessableEntity)]
    public async Task<IActionResult> SubmitRating(
        Guid ticketId,
        [FromBody] SubmitTicketRatingRequest request)
    {
        if (request == null)
            throw new TravelException(400, "StarsRequired", "Choose a rating from 1 to 5 stars.");

        var rating = await _ticketService.SubmitRatingAsync(GetUserId(), ticketId, request);
        return StatusCode(
            StatusCodes.Status201Created,
            new ApiResponse<TicketRatingSubmissionDto> { Message = "Rating submitted successfully.", Data = rating });
    }

    /// <summary>
    /// Generates a shareable link for a specific ticket.
    /// </summary>
    /// <param name="ticketId">The unique identifier of the ticket.</param>
    /// <returns>An ApiResponse containing the shareable link.</returns>
    /// <response code="200">Returns the shareable link.</response>
    /// <response code="401">If the user is not authenticated.</response>
    [HttpPost("{ticketId:guid}/share-link")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketShareLinkDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> ShareTicket(Guid ticketId)
    {
        await _ticketService.EnsureShareableTicketAsync(GetUserId(), ticketId);
        var lifetime = TimeSpan.FromHours(24);
        var token = _ticketShareProtector.Protect(ticketId.ToString("D"), lifetime);
        var path = $"/api/tickets/shared/{Uri.EscapeDataString(token)}";
        var publicBaseUrl = _configuration["TicketSharing:PublicApiBaseUrl"]?.TrimEnd('/');
        var url = string.IsNullOrWhiteSpace(publicBaseUrl) ? path : $"{publicBaseUrl}{path}";
        return Ok(new ApiResponse<TicketShareLinkDto>
        {
            Message = "Share link generated successfully.",
            Data = new TicketShareLinkDto(url, DateTime.UtcNow.Add(lifetime))
        });
    }

    /// <summary>
    /// Returns the details of a shared ticket using a shareable token.
    /// </summary>
    /// <param name="token">The shareable token.</param>
    /// <returns>An ApiResponse containing the ticket details.</returns>
    /// <response code="200">Returns the ticket details.</response>
    /// <response code="404">If the shareable token is invalid or expired.</response>
    [HttpGet("shared/{token}")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(ApiResponse<SharedTicketDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> SharedTicket(string token)
    {
        Guid ticketId;
        try
        {
            if (!Guid.TryParse(_ticketShareProtector.Unprotect(token), out ticketId))
                throw new CryptographicException("Invalid ticket share payload.");
        }
        catch (CryptographicException)
        {
            throw new TravelException(404, "ShareLinkNotFound", "The ticket share link is invalid or expired.");
        }

        return Ok(new ApiResponse<SharedTicketDto>
        {
            Message = "Shared ticket retrieved successfully.",
            Data = await _ticketService.GetSharedTicketAsync(ticketId)
        });
    }

    /// <summary>
    /// Changes the seat for a specific ticket for the authenticated user.
    /// </summary>
    /// <param name="ticketId">The unique identifier of the ticket.</param>
    /// <param name="request">The request containing the new seat information.</param>
    /// <returns>An ApiResponse containing the updated ticket details.</returns>
    /// <response code="200">Returns the updated ticket details.</response>
    /// <response code="400">If the request is invalid or the new seat is not provided.</response>
    /// <response code="401">If the user is not authenticated.</response>
    /// <exception cref="TravelException"></exception>
    [HttpPut("{ticketId:guid}/seat")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TicketDetailsDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), statusCode: StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> ChangeSeat(Guid ticketId, [FromBody] ChangeTicketSeatRequest request)
    {
        if (request == null)
            throw new TravelException(400, "ValidationError", "A new seat is required.");
        var result = await _ticketService.ChangeSeatAsync(GetUserId(), ticketId, request.SeatId);
        if (result.PreviousSeatId != result.SeatId)
        {
            var group = SeatsHub.GetTripGroup(result.TripRunId);
            await _seatsHub.Clients.Group(group).SendAsync("SeatStateChanged", new
            {
                seatId = result.PreviousSeatId,
                carriageNumber = result.PreviousCarriageNumber,
                state = "Available"
            });
            await _seatsHub.Clients.Group(group).SendAsync("SeatStateChanged", new
            {
                seatId = result.SeatId,
                carriageNumber = result.Ticket.CarriageNumber,
                state = "Booked"
            });

            var notifications = await _ticketService.NotifySeatAvailableAsync(result.TripRunId);
            await PublishNotificationsAsync(notifications);
        }
        return Ok(new ApiResponse<TicketDetailsDto> { Message = "Ticket details retrieved successfully.", Data = result.Ticket });
    }

    /// <summary>Subscribes the authenticated passenger to seat-availability alerts for a trip.</summary>
    [HttpPost("trip-runs/{tripRunId:guid}/seat-alerts")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<SeatAlertDto>), StatusCodes.Status201Created)]
    public async Task<IActionResult> CreateSeatAlert(Guid tripRunId)
    {
        var alert = await _ticketService.CreateSeatAlertAsync(GetUserId(), tripRunId);
        return StatusCode(StatusCodes.Status201Created, new ApiResponse<SeatAlertDto> { Message = "Seat alert created successfully.", Data = alert });
    }

    /// <summary>Removes the authenticated passenger's seat-availability alert for a trip.</summary>
    [HttpDelete("trip-runs/{tripRunId:guid}/seat-alerts")]
    [Authorize(Roles = "Passenger")]
    public async Task<IActionResult> DeleteSeatAlert(Guid tripRunId)
    {
        await _ticketService.DeleteSeatAlertAsync(GetUserId(), tripRunId);
        return NoContent();
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }

    private async Task PublishNotificationsAsync(
        IReadOnlyList<NotificationDto> notifications,
        CancellationToken cancellationToken = default)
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
                }, cancellationToken);
        }
    }
}
