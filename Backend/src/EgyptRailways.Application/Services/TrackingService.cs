using System.Data;
using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Application.DTOs.TravelDTOs;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public sealed class TrackingService
{
    private readonly AppDbContext _db;

    public TrackingService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<TrackingDto> GetTrackingAsync(Guid userId, Guid tripRunId)
    {
        var run = await _db.TrainRuns.AsNoTracking()
            .AsSplitQuery()
            .Include(item => item.Stops)
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .SingleOrDefaultAsync(item => item.Id == tripRunId);

        if (run == null)
            throw new TravelException(404, "TripRunNotFound", "The requested trip run was not found.");

        if (!await HasPassengerAccessAsync(userId, tripRunId, run.Status))
            throw new TravelException(403, "NotPassengerOnTrip", "You do not have a ticket for this trip.");

        return BuildTrackingDto(run, DateTime.UtcNow);
    }

    public async Task<bool> CanTrackAsync(Guid userId, Guid tripRunId)
    {
        var status = await _db.TrainRuns.AsNoTracking()
            .Where(run => run.Id == tripRunId)
            .Select(run => (TrainRunStatus?)run.Status)
            .SingleOrDefaultAsync();
        return status.HasValue && await HasPassengerAccessAsync(userId, tripRunId, status.Value);
    }

    public async Task<PlatformChangeResult> ChangePlatformAsync(
        Guid tripRunId,
        Guid routeStopId,
        string platform,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(platform))
            throw new TravelException(400, "InvalidPlatform", "Platform must contain between 1 and 40 characters.");

        platform = platform.Trim();
        if (platform.Length > 40)
            throw new TravelException(400, "InvalidPlatform", "Platform must contain between 1 and 40 characters.");

        await using var transaction = await _db.Database.BeginTransactionAsync(
            IsolationLevel.Serializable,
            cancellationToken);

        var run = await _db.TrainRuns
            .Include(item => item.TrainSchedule)
            .SingleOrDefaultAsync(item => item.Id == tripRunId, cancellationToken);
        if (run == null)
            throw new TravelException(404, "TripRunNotFound", "The requested trip run was not found.");
        if (run.Status is TrainRunStatus.Completed or TrainRunStatus.Cancelled)
            throw new TravelException(422, "TripRunNotActive", "A completed or cancelled trip cannot have its platform changed.");

        var routeStop = await _db.RouteStops.AsNoTracking()
            .SingleOrDefaultAsync(
                stop => stop.Id == routeStopId && stop.RouteId == run.TrainSchedule.RouteId,
                cancellationToken);
        if (routeStop == null)
            throw new TravelException(404, "RouteStopNotFound", "The stop does not belong to this trip's route.");

        var runStop = await _db.TrainRunStops
            .SingleOrDefaultAsync(
                stop => stop.TrainRunId == tripRunId && stop.RouteStopId == routeStopId,
                cancellationToken);
        var currentPlatform = runStop?.Platform ?? routeStop.DefaultPlatform;
        if (string.Equals(currentPlatform, platform, StringComparison.OrdinalIgnoreCase))
        {
            await transaction.CommitAsync(cancellationToken);
            return new PlatformChangeResult(false, []);
        }

        var changedAt = DateTime.UtcNow;
        if (runStop == null)
        {
            runStop = new TrainRunStop
            {
                TrainRunId = tripRunId,
                RouteStopId = routeStopId,
                Platform = platform,
                PlatformChangedAtUtc = changedAt
            };
            _db.TrainRunStops.Add(runStop);
        }
        else
        {
            runStop.Platform = platform;
            runStop.PlatformChangedAtUtc = changedAt;
        }

        var userIds = await _db.Tickets
            .Where(ticket => ticket.TrainRunId == tripRunId &&
                (ticket.Status == TicketStatus.PendingActivation || ticket.Status == TicketStatus.Activated))
            .Select(ticket => ticket.Booking.BookerUserId)
            .Where(userId => userId.HasValue)
            .Select(userId => userId!.Value)
            .Distinct()
            .ToListAsync(cancellationToken);

        var notifications = userIds.Select(userId => new Notification
        {
            UserId = userId,
            Type = NotificationType.PlatformChanged,
            TitleAr = "تغيير رصيف القطار",
            TitleEn = "Platform changed",
            BodyAr = $"تم تغيير رصيف القطار إلى {platform}.",
            BodyEn = $"The train platform has changed to {platform}.",
            TrainRunId = tripRunId
        }).ToList();
        _db.Notifications.AddRange(notifications);
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new PlatformChangeResult(true, notifications.Select(notification => new NotificationDto(
            notification.Id,
            notification.UserId,
            notification.Type.ToString(),
            notification.TitleEn,
            notification.BodyEn,
            notification.TicketId,
            notification.TrainRunId,
            notification.IsRead,
            notification.CreatedAtUtc)).ToList());
    }

    public static TrackingDto BuildTrackingDto(TrainRun run, DateTime nowUtc)
    {
        var stops = run.TrainSchedule.Route.Stops.OrderBy(stop => stop.Sequence).ToList();
        if (stops.Count == 0)
            throw new InvalidOperationException($"Trip run {run.Id} has no route stops.");

        var start = TravelService.GetDepartureDateTime(run, stops[0]);
        var arrival = TravelService.GetArrivalDateTime(run, stops[^1]);
        var isOperational = run.TrainSchedule.IsActive &&
            run.TrainSchedule.Train.IsActive &&
            run.TrainSchedule.Route.IsActive;
        var status = run.Status == TrainRunStatus.Cancelled
            ? "Cancelled"
            : !isOperational
                ? "NotRunning"
                : run.Status == TrainRunStatus.Completed || nowUtc >= arrival
                    ? "Completed"
                    : nowUtc >= start ? "InProgress" : "Scheduled";

        var progressPercent = status == "Completed"
            ? 100
            : status == "NotRunning"
                ? 0
                : arrival <= start
            ? nowUtc >= arrival ? 100 : 0
            : (int)Math.Clamp(
                Math.Round((nowUtc - start).TotalMilliseconds / (arrival - start).TotalMilliseconds * 100),
                0,
                100);

        var currentIndex = 0;
        for (var index = 1; index < stops.Count; index++)
        {
            if (nowUtc < TravelService.GetArrivalDateTime(run, stops[index]))
                break;
            currentIndex = index;
        }
        if (status == "Completed")
            currentIndex = stops.Count - 1;

        var stopDtos = stops.Select((stop, index) => new TrackingStopDto(
            stop.StationId,
            stop.Station.NameAr,
            stop.Station.NameEn,
            stop.ArrivalTime.HasValue ? TravelService.GetArrivalDateTime(run, stop) : null,
            stop.DepartureTime.HasValue ? TravelService.GetDepartureDateTime(run, stop) : null,
            index < currentIndex ? "Passed" : index == currentIndex ? "Current" : "Upcoming")).ToList();
        var currentStop = stops[currentIndex];
        var platform = run.Stops.FirstOrDefault(stop => stop.RouteStopId == currentStop.Id)?.Platform
            ?? currentStop.DefaultPlatform;

        decimal? remainingKm = status switch
        {
            "Completed" => 0m,
            "Cancelled" or "NotRunning" => null,
            _ => GetRemainingDistanceKm(run, stops, nowUtc)
        };

        return new TrackingDto(
            status,
            stopDtos[currentIndex],
            currentIndex + 1 < stopDtos.Count ? stopDtos[currentIndex + 1] : null,
            progressPercent,
            remainingKm,
            arrival,
            platform,
            null,
            stopDtos);
    }

    private async Task<bool> HasPassengerAccessAsync(Guid userId, Guid tripRunId, TrainRunStatus runStatus)
    {
        return await _db.Tickets.AsNoTracking().AnyAsync(ticket =>
            ticket.TrainRunId == tripRunId &&
            ticket.Booking.BookerUserId == userId &&
            (ticket.Status == TicketStatus.PendingActivation ||
             ticket.Status == TicketStatus.Activated ||
             ticket.Status == TicketStatus.Completed ||
             runStatus == TrainRunStatus.Cancelled && ticket.Status == TicketStatus.Cancelled));
    }

    private static decimal? GetRemainingDistanceKm(
        TrainRun run,
        IReadOnlyList<RouteStop> stops,
        DateTime nowUtc)
    {
        var totalDistance = stops.Skip(1).Sum(stop => stop.DistanceFromPreviousKm);
        if (totalDistance <= 0m)
            return null;

        var travelled = 0m;
        for (var index = 1; index < stops.Count; index++)
        {
            var departure = TravelService.GetDepartureDateTime(run, stops[index - 1]);
            var segmentArrival = TravelService.GetArrivalDateTime(run, stops[index]);
            var segmentDistance = stops[index].DistanceFromPreviousKm;

            if (nowUtc <= departure)
                return decimal.Round(totalDistance - travelled, 1);
            if (nowUtc < segmentArrival && segmentArrival > departure)
            {
                var elapsed = (nowUtc - departure).TotalMilliseconds;
                var duration = (segmentArrival - departure).TotalMilliseconds;
                travelled += segmentDistance * (decimal)(elapsed / duration);
                return decimal.Round(Math.Max(0m, totalDistance - travelled), 1);
            }

            travelled += segmentDistance;
        }

        return 0m;
    }
}
