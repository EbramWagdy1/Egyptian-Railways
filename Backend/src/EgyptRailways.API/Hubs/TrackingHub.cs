using System.Security.Claims;
using EgyptRailways.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace EgyptRailways.API.Hubs;

[Authorize(Roles = "Passenger")]
public sealed class TrackingHub : Hub
{
    private readonly TrackingService _trackingService;

    public TrackingHub(TrackingService trackingService)
    {
        _trackingService = trackingService;
    }

    public async Task JoinTrip(Guid tripRunId)
    {
        var value = Context.User?.FindFirstValue(ClaimTypes.NameIdentifier);
        if (!Guid.TryParse(value, out var userId) ||
            !await _trackingService.CanTrackAsync(userId, tripRunId))
        {
            throw new HubException("You do not have permission to track this trip.");
        }

        await Groups.AddToGroupAsync(Context.ConnectionId, GetTripGroup(tripRunId));
    }

    public Task LeaveTrip(Guid tripRunId) =>
        Groups.RemoveFromGroupAsync(Context.ConnectionId, GetTripGroup(tripRunId));

    public static string GetTripGroup(Guid tripRunId) => $"trip:{tripRunId:D}";
}
