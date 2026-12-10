using EgyptRailways.API.Hubs;
using EgyptRailways.Application.Services;
using EgyptRailways.Infrastructure.Data;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.API.Services;

public sealed class SeatHoldExpirationService : BackgroundService
{
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly IHubContext<SeatsHub> _seatsHub;
    private readonly IHubContext<NotificationsHub> _notificationsHub;
    private readonly ILogger<SeatHoldExpirationService> _logger;

    public SeatHoldExpirationService(
        IServiceScopeFactory scopeFactory,
        IHubContext<SeatsHub> seatsHub,
        IHubContext<NotificationsHub> notificationsHub,
        ILogger<SeatHoldExpirationService> logger)
    {
        _scopeFactory = scopeFactory;
        _seatsHub = seatsHub;
        _notificationsHub = notificationsHub;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromSeconds(30));
        while (await timer.WaitForNextTickAsync(stoppingToken))
        {
            try
            {
                await ExpireHoldsAsync(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception exception)
            {
                _logger.LogError(exception, "Failed to expire seat holds.");
            }
        }
    }

    private async Task ExpireHoldsAsync(CancellationToken cancellationToken)
    {
        await using var scope = _scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var ticketService = scope.ServiceProvider.GetRequiredService<TicketService>();
        var now = DateTime.UtcNow;
        var expired = await db.SeatHolds
            .Include(hold => hold.Seat).ThenInclude(seat => seat.Carriage)
            .Where(hold => hold.ExpiresAtUtc <= now)
            .ToListAsync(cancellationToken);
        if (expired.Count == 0)
            return;

        db.SeatHolds.RemoveRange(expired);
        await db.SaveChangesAsync(cancellationToken);
        foreach (var hold in expired)
        {
            var group = SeatsHub.GetTripGroup(hold.TrainRunId);
            await _seatsHub.Clients.Group(group).SendAsync("HoldExpired", new { holdId = hold.Id }, cancellationToken);
            await _seatsHub.Clients.Group(group).SendAsync("SeatStateChanged", new
            {
                seatId = hold.SeatId,
                carriageNumber = hold.Seat.Carriage.Number,
                state = "Available"
            }, cancellationToken);
        }

        foreach (var runId in expired.Select(hold => hold.TrainRunId).Distinct())
        {
            var notifications = await ticketService.NotifySeatAvailableAsync(runId);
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
}
