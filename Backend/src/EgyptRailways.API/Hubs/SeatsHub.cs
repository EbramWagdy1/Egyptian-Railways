using EgyptRailways.Application.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;

namespace EgyptRailways.API.Hubs;

[Authorize(Roles = "Passenger,Cashier")]
public sealed class SeatsHub : Hub
{
    public async Task JoinTrip(Guid tripRunId)
    {
        await Groups.AddToGroupAsync(Context.ConnectionId, GetTripGroup(tripRunId));
    }

    public Task LeaveTrip(Guid tripRunId) =>
        Groups.RemoveFromGroupAsync(Context.ConnectionId, GetTripGroup(tripRunId));

    public static string GetTripGroup(Guid tripRunId) => $"trip:{tripRunId:D}";
}
