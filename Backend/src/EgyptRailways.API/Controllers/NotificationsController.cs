using System.Security.Claims;
using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Application.Services;
using EgyptRailways.Shared.Helpers;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EgyptRailways.API.Controllers;

[ApiController]
[Authorize]
[Route("api/notifications")]
public sealed class NotificationsController : ControllerBase
{
    private readonly NotificationService _notificationService;

    public NotificationsController(NotificationService notificationService)
    {
        _notificationService = notificationService;
    }

    /// <summary>Lists the authenticated user's notifications with optional category and pagination filters.</summary>
    /// <param name="category">Optional category filter (e.g., "all", "unread", "system").</param>
    /// <param name="page">Optional page number for pagination (default is 1).</param>
    /// <param name="pageSize">Optional page size for pagination (default is 20).</param>
    /// <param name="cancellationToken">Cancellation token for the request.</param>
    /// <returns>An IActionResult containing a paginated list of notifications.</returns>
    /// <response code="200">Notifications retrieved successfully.</response>
    /// <response code="400">Invalid request data.</response>
    /// <response code="401">The user is not authenticated.</response>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<PageDto<NotificationDto>>), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> GetNotifications(
        [FromQuery] string? category = "all",
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        var notifications = await _notificationService.GetNotificationsAsync(
            GetUserId(),
            category,
            page,
            pageSize,
            cancellationToken);
        return Ok(new ApiResponse<PageDto<NotificationDto>> { Message = "Notifications retrieved successfully.", Data = notifications });
    }

    /// <summary>Marks one of the authenticated user's notifications as read.</summary>
    [HttpPost("{id:guid}/read")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(ApiErrorResponse), StatusCodes.Status404NotFound)]
    public async Task<IActionResult> MarkAsRead(Guid id, CancellationToken cancellationToken)
    {
        await _notificationService.MarkAsReadAsync(GetUserId(), id, cancellationToken);
        return NoContent();
    }

    /// <summary>Marks all notifications for the authenticated user as read.</summary>
    [HttpPost("read-all")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<IActionResult> MarkAllAsRead(CancellationToken cancellationToken)
    {
        await _notificationService.MarkAllAsReadAsync(GetUserId(), cancellationToken);
        return NoContent();
    }

    private Guid GetUserId()
    {
        var userIdValue = User.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(userIdValue, out var userId))
            throw new TravelException(401, "NotAuthenticated", "The authenticated token has no valid user identifier.");
        return userId;
    }
}
