using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.API.Services;

public sealed class TripRunGenerationService : BackgroundService
{
    private const int DaysAhead = 60;

    private readonly IServiceScopeFactory _scopeFactory;
    private readonly ILogger<TripRunGenerationService> _logger;

    public TripRunGenerationService(
        IServiceScopeFactory scopeFactory,
        ILogger<TripRunGenerationService> logger)
    {
        _scopeFactory = scopeFactory;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await GenerateRunsAsync(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception exception)
            {
                _logger.LogError(exception, "Failed to generate scheduled train runs.");
            }

            try
            {
                await Task.Delay(TimeSpan.FromHours(24), stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
        }
    }

    private async Task GenerateRunsAsync(CancellationToken cancellationToken)
    {
        await using var scope = _scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var until = today.AddDays(DaysAhead);

        var schedules = await db.TrainSchedules
            .Where(schedule => schedule.IsActive && schedule.Train.IsActive && schedule.Route.IsActive &&
                schedule.ValidFrom < until &&
                (!schedule.ValidTo.HasValue || schedule.ValidTo.Value >= today))
            .ToListAsync(cancellationToken);

        var existingKeys = (await db.TrainRuns
                .Where(run => run.TravelDate >= today && run.TravelDate < until)
                .Select(run => new { run.TrainScheduleId, run.TravelDate })
                .ToListAsync(cancellationToken))
            .Select(run => (run.TrainScheduleId, run.TravelDate))
            .ToHashSet();

        var newRuns = new List<TrainRun>();

        for (var date = today; date < until; date = date.AddDays(1))
        {
            var dayFlag = (WeekDays)(1 << (int)date.DayOfWeek);

            foreach (var schedule in schedules)
            {
                if (date < schedule.ValidFrom ||
                    (schedule.ValidTo.HasValue && date > schedule.ValidTo.Value) ||
                    (schedule.DepartureDays & dayFlag) == 0 ||
                    existingKeys.Contains((schedule.Id, date)))
                {
                    continue;
                }

                newRuns.Add(new TrainRun
                {
                    Id = Guid.NewGuid(),
                    CreatedAtUtc = DateTime.UtcNow,
                    TrainScheduleId = schedule.Id,
                    TravelDate = date,
                    Status = TrainRunStatus.Scheduled
                });
            }
        }

        if (newRuns.Count > 0)
        {
            await db.TrainRuns.AddRangeAsync(newRuns, cancellationToken);
            await db.SaveChangesAsync(cancellationToken);
        }

        await FillMissingAssignmentsAsync(db, today, until, cancellationToken);
    }

    // أي رحلة في الفترة من غير كوندكتورز بتاخد التعيينات من آخر رحلة متعينة لنفس الـ schedule
    private static async Task FillMissingAssignmentsAsync(
        AppDbContext db,
        DateOnly today,
        DateOnly until,
        CancellationToken cancellationToken)
    {
        var windowRuns = await db.TrainRuns.AsNoTracking()
            .Where(run => run.TravelDate >= today && run.TravelDate < until)
            .Select(run => new { run.Id, run.TrainScheduleId })
            .ToListAsync(cancellationToken);

        var assignedRunIds = (await db.ConductorAssignments.AsNoTracking()
                .Select(item => item.TrainRunId)
                .Distinct()
                .ToListAsync(cancellationToken))
            .ToHashSet();

        var missingRuns = windowRuns.Where(run => !assignedRunIds.Contains(run.Id)).ToList();
        if (missingRuns.Count == 0)
            return;

        var scheduleIds = missingRuns.Select(run => run.TrainScheduleId).Distinct().ToList();

        var templateRows = await (
                from assignment in db.ConductorAssignments.AsNoTracking()
                join run in db.TrainRuns.AsNoTracking() on assignment.TrainRunId equals run.Id
                where scheduleIds.Contains(run.TrainScheduleId)
                select new
                {
                    run.TrainScheduleId,
                    run.TravelDate,
                    assignment.CarriageId,
                    assignment.StaffUserId
                })
            .ToListAsync(cancellationToken);

        // آخر تاريخ متعين لكل schedule، ونأخد تعييناته كقالب
        var templates = templateRows
            .GroupBy(row => row.TrainScheduleId)
            .ToDictionary(
                group => group.Key,
                group =>
                {
                    var latest = group.Max(row => row.TravelDate);
                    return group.Where(row => row.TravelDate == latest).ToList();
                });

        var newAssignments = new List<ConductorAssignment>();
        foreach (var run in missingRuns)
        {
            if (!templates.TryGetValue(run.TrainScheduleId, out var template))
                continue;

            foreach (var row in template)
            {
                newAssignments.Add(new ConductorAssignment
                {
                    Id = Guid.NewGuid(),
                    CreatedAtUtc = DateTime.UtcNow,
                    TrainRunId = run.Id,
                    CarriageId = row.CarriageId,
                    StaffUserId = row.StaffUserId
                });
            }
        }

        if (newAssignments.Count == 0)
            return;

        await db.ConductorAssignments.AddRangeAsync(newAssignments, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
    }
}