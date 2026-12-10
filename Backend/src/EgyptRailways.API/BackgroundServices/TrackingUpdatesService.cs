using EgyptRailways.API.Hubs;
using EgyptRailways.Application.Services;
using EgyptRailways.Infrastructure.Data;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;
using System.Collections.Concurrent;

namespace EgyptRailways.API.Services;

public sealed class TrackingUpdatesService : BackgroundService
{
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly IHubContext<TrackingHub> _trackingHub;
    private readonly ILogger<TrackingUpdatesService> _logger;
    private readonly ConcurrentDictionary<Guid, string> _lastStatuses = new();

    public TrackingUpdatesService(
        IServiceScopeFactory scopeFactory,
        IHubContext<TrackingHub> trackingHub,
        ILogger<TrackingUpdatesService> logger)
    {
        _scopeFactory = scopeFactory;
        _trackingHub = trackingHub;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromSeconds(30));
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await PublishUpdatesAsync(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception exception)
            {
                _logger.LogError(exception, "Failed to publish trip tracking updates.");
            }

            try
            {
                if (!await timer.WaitForNextTickAsync(stoppingToken))
                    break;
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
        }
    }

    private async Task PublishUpdatesAsync(CancellationToken cancellationToken)
    {
        await using var scope = _scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var today = DateOnly.FromDateTime(DateTime.Now);
        var runs = await db.TrainRuns.AsNoTracking()
            .Include(run => run.Stops)
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .Where(run => run.TravelDate >= today.AddDays(-1) && run.TravelDate <= today)
            .ToListAsync(cancellationToken);

        var now = DateTime.UtcNow;
        foreach (var run in runs)
        {
            var tracking = TrackingService.BuildTrackingDto(run, now);
            var statusChanged = _lastStatuses.TryGetValue(run.Id, out var previousStatus) &&
                !string.Equals(previousStatus, tracking.Status, StringComparison.Ordinal);
            _lastStatuses[run.Id] = tracking.Status;

            if (statusChanged)
            {
                await _trackingHub.Clients.Group(TrackingHub.GetTripGroup(run.Id))
                    .SendAsync("TripStatusChanged", new { tripRunId = run.Id, status = tracking.Status }, cancellationToken);
            }

            if (tracking.Status is "Scheduled" or "InProgress" || statusChanged)
            {
                await _trackingHub.Clients.Group(TrackingHub.GetTripGroup(run.Id))
                    .SendAsync("TrackingUpdated", tracking, cancellationToken);
            }
        }

        var activeIds = runs.Select(run => run.Id).ToHashSet();
        foreach (var trackedId in _lastStatuses.Keys)
        {
            if (!activeIds.Contains(trackedId))
                _lastStatuses.TryRemove(trackedId, out _);
        }
    }
}
