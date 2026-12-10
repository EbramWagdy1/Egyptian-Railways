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
[Route("api")]
public sealed class TrackingController : ControllerBase
{
    private readonly TrackingService _trackingService;
    private readonly IHubContext<TrackingHub> _trackingHub;
    private readonly IHubContext<NotificationsHub> _notificationsHub;

    public TrackingController(
        TrackingService trackingService,
        IHubContext<TrackingHub> trackingHub,
        IHubContext<NotificationsHub> notificationsHub)
    {
        _trackingService = trackingService;
        _trackingHub = trackingHub;
        _notificationsHub = notificationsHub;
    }

    /// <summary>Returns real-time tracking details for a trip the passenger is authorized to view.</summary>
    /// <param name="tripRunId">The ID of the trip run to track.</param>
    /// <returns>Real-time tracking details for the specified trip run.</returns>
    /// <response code="200">Returns the tracking details for the specified trip run.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user is not authorized to view the tracking details.</response>
    [HttpGet("trip-runs/{tripRunId:guid}/tracking")]
    [Authorize(Roles = "Passenger")]
    [ProducesResponseType(typeof(ApiResponse<TrackingDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> GetTracking(Guid tripRunId)
    {
        var tracking = await _trackingService.GetTrackingAsync(GetUserId(), tripRunId);
        return Ok(new ApiResponse<TrackingDto> { Message = "Tracking details retrieved successfully.", Data = tracking });
    }

    /// <summary>Changes a trip stop's platform and broadcasts the update to affected passengers.</summary>
    /// <param name="tripRunId">The ID of the trip run.</param>
    /// <param name="routeStopId">The ID of the route stop.</param>
    /// <param name="request">The request containing the new platform information.</param>
    /// <param name="cancellationToken">A cancellation token to cancel the operation.</param>
    /// <returns>No content if the platform was changed successfully.</returns>
    /// <response code="204">Platform changed successfully.</response>
    /// <response code="401">The user is not authenticated.</response>
    /// <response code="403">The user is not authorized to change the platform.</response>
    [HttpPut("admin/trip-runs/{tripRunId:guid}/stops/{routeStopId:guid}/platform")]
    [Authorize(Roles = "Administrator")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status403Forbidden)]
    public async Task<IActionResult> ChangePlatform(
        Guid tripRunId,
        Guid routeStopId,
        [FromBody] ChangePlatformRequest request,
        CancellationToken cancellationToken)
    {
        var result = await _trackingService.ChangePlatformAsync(
            tripRunId,
            routeStopId,
            request.Platform,
            cancellationToken);
        var platform = request.Platform.Trim();

        if (result.Changed)
        {
            await _trackingHub.Clients.Group(TrackingHub.GetTripGroup(tripRunId))
                .SendAsync("PlatformChanged", new { tripRunId, routeStopId, platform }, cancellationToken);
            await PublishNotificationsAsync(result.Notifications, tripRunId, platform, cancellationToken);
        }

        return NoContent();
    }

    private Guid GetUserId()
    {
        var value = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (Guid.TryParse(value, out var userId))
            return userId;

        throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
    }

    private async Task PublishNotificationsAsync(
        IReadOnlyList<NotificationDto> notifications,
        Guid tripRunId,
        string platform,
        CancellationToken cancellationToken)
    {
        foreach (var notification in notifications)
        {
            var group = _notificationsHub.Clients.Group(NotificationsHub.GetUserGroup(notification.UserId));
            await group.SendAsync("NotificationReceived", new
            {
                notification.Id,
                notification.Type,
                notification.Title,
                notification.Body,
                notification.TicketId,
                notification.TripRunId
            }, cancellationToken);
            await group.SendAsync("PlatformChanged", new { tripRunId, platform }, cancellationToken);
        }
    }
}

public sealed record ChangePlatformRequest(string Platform);
