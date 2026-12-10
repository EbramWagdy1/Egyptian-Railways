using EgyptRailways.API.Hubs;
using EgyptRailways.Application.Services;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Infrastructure.Data;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.API.Services;

public sealed class TicketLifecycleService : BackgroundService
{
    private readonly IServiceScopeFactory _scopeFactory;
    private readonly IHubContext<SeatsHub> _seatsHub;
    private readonly IHubContext<NotificationsHub> _notificationsHub;
    private readonly ILogger<TicketLifecycleService> _logger;

    public TicketLifecycleService(
        IServiceScopeFactory scopeFactory,
        IHubContext<SeatsHub> seatsHub,
        IHubContext<NotificationsHub> notificationsHub,
        ILogger<TicketLifecycleService> logger)
    {
        _scopeFactory = scopeFactory;
        _seatsHub = seatsHub;
        _notificationsHub = notificationsHub;
        _logger = logger;
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(1));
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                await ProcessLifecycleAsync(stoppingToken);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception exception)
            {
                _logger.LogError(exception, "Failed to process ticket lifecycle changes.");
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

    private async Task ProcessLifecycleAsync(CancellationToken cancellationToken)
    {
        await using var scope = _scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var now = DateTime.UtcNow;
        var changedSeats = new List<(Guid RunId, Guid SeatId, int CarriageNumber)>();
        var notifications = new List<Notification>();

        var pendingTickets = await db.Tickets
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .Include(ticket => ticket.FromStop)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule)
                .ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops)
            .Where(ticket => ticket.Status == TicketStatus.PendingActivation)
            .ToListAsync(cancellationToken);

        foreach (var ticket in pendingTickets)
        {
            var departure = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
            if (departure.AddMinutes(-30) > now)
                continue;

            ticket.Status = TicketStatus.AutoCancelled;
            ticket.CancellationReason = CancellationReason.NotActivatedInTime;
            ticket.CancelledAtUtc = now;
            changedSeats.Add((ticket.TrainRunId, ticket.SeatId, ticket.Seat.Carriage.Number));

            var fineUserId = ticket.Booking.BookerUserId ?? ticket.Booking.CreatedByStaffUserId;
            if (fineUserId is Guid userId)
            {
                db.Fines.Add(new Fine
                {
                    TicketId = ticket.Id,
                    UserId = userId,
                    Amount = decimal.Round(ticket.Price / 8m, 2, MidpointRounding.AwayFromZero),
                    Reason = FineReason.NotActivatedBeforeDeparture,
                    IsSettled = false
                });
                notifications.Add(new Notification
                {
                    UserId = userId,
                    Type = NotificationType.TicketAutoCancelled,
                    TitleAr = "تم إلغاء التذكرة تلقائيًا",
                    TitleEn = "Ticket automatically cancelled",
                    BodyAr = "لم يتم تفعيل التذكرة قبل موعد المغادرة، وتم تسجيل غرامة.",
                    BodyEn = "The ticket was not activated before departure and a fine was recorded.",
                    TicketId = ticket.Id,
                    TrainRunId = ticket.TrainRunId
                });
            }
        }

        var activatedTickets = await db.Tickets
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.FromStop)
            .Include(ticket => ticket.TrainRun)
            .Where(ticket => ticket.Status == TicketStatus.Activated)
            .ToListAsync(cancellationToken);
        var reminderTickets = pendingTickets
            .Concat(activatedTickets)
            .Where(ticket =>
                ticket.Status is TicketStatus.PendingActivation or TicketStatus.Activated &&
                ticket.Booking.BookerUserId.HasValue)
            .ToList();
        var reminderTicketIds = reminderTickets.Select(ticket => ticket.Id).ToList();
        var sentTicketNotifications = reminderTicketIds.Count == 0
            ? []
            : await db.Notifications.AsNoTracking()
                .Where(notification =>
                    notification.TicketId.HasValue &&
                    reminderTicketIds.Contains(notification.TicketId.Value) &&
                    (notification.Type == NotificationType.BookingConfirmed ||
                     notification.Type == NotificationType.TripReminder ||
                     notification.Type == NotificationType.ActivationReminder))
                .Select(notification => new
                {
                    TicketId = notification.TicketId!.Value,
                    notification.Type
                })
                .ToListAsync(cancellationToken);
        var sentNotificationKeys = sentTicketNotifications
            .Select(notification => (notification.TicketId, notification.Type))
            .ToHashSet();

        foreach (var ticket in reminderTickets)
        {
            if (ticket.TrainRun.Status == TrainRunStatus.Cancelled)
                continue;

            var timeUntilDeparture =
                TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop) - now;
            if (timeUntilDeparture <= TimeSpan.Zero)
                continue;

            if (ticket.Status == TicketStatus.Activated &&
                ticket.ActivatedAtUtc is DateTime activatedAt &&
                activatedAt <= now &&
                activatedAt >= now.AddMinutes(-2) &&
                sentNotificationKeys.Add((ticket.Id, NotificationType.BookingConfirmed)))
            {
                notifications.Add(new Notification
                {
                    UserId = ticket.Booking.BookerUserId!.Value,
                    Type = NotificationType.BookingConfirmed,
                    TitleAr = "تم تفعيل التذكرة",
                    TitleEn = "Ticket activated",
                    BodyAr = "تم تفعيل تذكرتك بنجاح.",
                    BodyEn = "Your ticket has been activated.",
                    TicketId = ticket.Id,
                    TrainRunId = ticket.TrainRunId
                });
            }

            if (timeUntilDeparture <= TimeSpan.FromHours(1) &&
                sentNotificationKeys.Add((ticket.Id, NotificationType.TripReminder)))
            {
                notifications.Add(new Notification
                {
                    UserId = ticket.Booking.BookerUserId!.Value,
                    Type = NotificationType.TripReminder,
                    TitleAr = "تذكير بموعد الرحلة",
                    TitleEn = "Upcoming trip",
                    BodyAr = "موعد رحلتك يقترب. افتح تفاصيل التذكرة لمراجعة موعد المغادرة.",
                    BodyEn = "Your trip is approaching. Open your ticket details to review the departure time.",
                    TicketId = ticket.Id,
                    TrainRunId = ticket.TrainRunId
                });
            }

            if (ticket.Status == TicketStatus.PendingActivation &&
                timeUntilDeparture > TimeSpan.FromMinutes(30) &&
                timeUntilDeparture <= TimeSpan.FromMinutes(45) &&
                sentNotificationKeys.Add((ticket.Id, NotificationType.ActivationReminder)))
            {
                notifications.Add(new Notification
                {
                    UserId = ticket.Booking.BookerUserId!.Value,
                    Type = NotificationType.ActivationReminder,
                    TitleAr = "يرجى تفعيل تذكرتك",
                    TitleEn = "Activate your ticket",
                    BodyAr = "يرجى تفعيل التذكرة قبل موعد إغلاق التفعيل.",
                    BodyEn = "Please activate your ticket before the activation cutoff.",
                    TicketId = ticket.Id,
                    TrainRunId = ticket.TrainRunId
                });
            }
        }

        var runs = await db.TrainRuns
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops)
            .Include(run => run.Tickets).ThenInclude(ticket => ticket.Booking)
            .Where(run => run.Status == TrainRunStatus.Scheduled || run.Status == TrainRunStatus.InProgress)
            .ToListAsync(cancellationToken);

        foreach (var run in runs)
        {
            var stops = run.TrainSchedule.Route.Stops.OrderBy(stop => stop.Sequence).ToList();
            if (stops.Count == 0)
                continue;

            var departure = TravelService.GetDepartureDateTime(run, stops[0]);
            var arrival = TravelService.GetArrivalDateTime(run, stops[^1]);
            if (run.Status == TrainRunStatus.Scheduled && departure <= now)
                run.Status = TrainRunStatus.InProgress;
            if (arrival > now)
                continue;

            run.Status = TrainRunStatus.Completed;
            foreach (var ticket in run.Tickets.Where(ticket => ticket.Status == TicketStatus.Activated))
            {
                ticket.Status = TicketStatus.Completed;
                ticket.UsedAtUtc = now;
            }

            foreach (var booking in run.Tickets.Select(ticket => ticket.Booking).DistinctBy(booking => booking.Id))
            {
                if (booking.Tickets.All(ticket => ticket.Status is TicketStatus.Completed or TicketStatus.Cancelled or TicketStatus.AutoCancelled))
                {
                    booking.Status = booking.Tickets.Any(ticket => ticket.Status == TicketStatus.Completed)
                        ? BookingStatus.Completed
                        : BookingStatus.Cancelled;
                    if (booking.Status == BookingStatus.Cancelled)
                        booking.CancelledAtUtc ??= now;
                }
            }
        }

        var completedBookings = runs.Where(run => run.Status == TrainRunStatus.Completed)
            .SelectMany(run => run.Tickets)
            .Where(ticket => ticket.Status == TicketStatus.Completed && ticket.Booking.BookerUserId.HasValue)
            .Select(ticket => ticket.Booking)
            .DistinctBy(booking => booking.Id)
            .ToList();
        foreach (var booking in completedBookings)
        {
            var referenceId = booking.Id.ToString("N");
            var alreadyAwarded = await db.PointTransactions.AnyAsync(transaction =>
                transaction.UserId == booking.BookerUserId &&
                transaction.Reason == PointReason.CompletedTrip &&
                transaction.ReferenceId == referenceId,
                cancellationToken);
            if (alreadyAwarded)
                continue;

            var account = await db.LoyaltyAccounts.SingleOrDefaultAsync(
                item => item.UserId == booking.BookerUserId,
                cancellationToken);
            if (account == null)
            {
                account = new LoyaltyAccount { UserId = booking.BookerUserId!.Value };
                db.LoyaltyAccounts.Add(account);
            }
            account.Points += 20;
            account.LifetimePoints += 20;
            account.UpdateTier();
            db.PointTransactions.Add(new PointTransaction
            {
                UserId = booking.BookerUserId!.Value,
                Points = 20,
                Reason = PointReason.CompletedTrip,
                ReferenceId = referenceId
            });
        }

        var expiredBenefits = await db.RewardRedemptions
            .Include(benefit => benefit.Reward)
            .Where(benefit =>
                benefit.UsedAtUtc == null &&
                benefit.ExpiredAtUtc == null &&
                benefit.ExpiresAtUtc <= now)
            .ToListAsync(cancellationToken);
        foreach (var benefit in expiredBenefits)
        {
            benefit.ExpiredAtUtc = now;
            notifications.Add(new Notification
            {
                UserId = benefit.UserId,
                Type = NotificationType.RewardExpired,
                TitleAr = "انتهت صلاحية المكافأة",
                TitleEn = "Reward expired",
                BodyAr = $"انتهت صلاحية مكافأة {benefit.Reward.TitleAr}.",
                BodyEn = $"Your {benefit.Reward.TitleEn} benefit has expired."
            });
        }

        var freedRunIds = changedSeats.Select(seat => seat.RunId).Distinct().ToList();
        if (freedRunIds.Count != 0)
        {
            var alertedUsers = await db.SeatAlerts.AsNoTracking()
                .Where(alert => freedRunIds.Contains(alert.TrainRunId))
                .Select(alert => new { alert.UserId, alert.TrainRunId })
                .ToListAsync(cancellationToken);
            notifications.AddRange(alertedUsers.Select(alert => new Notification
            {
                UserId = alert.UserId,
                Type = NotificationType.SeatAvailable,
                TitleAr = "مقعد متاح",
                TitleEn = "A seat is available",
                BodyAr = "أصبح هناك مقعد متاح في رحلة تتابعها.",
                BodyEn = "A seat has become available on a trip you are watching.",
                TrainRunId = alert.TrainRunId
            }));
        }

        if (changedSeats.Count == 0 && notifications.Count == 0 && !db.ChangeTracker.HasChanges())
            return;

        db.Notifications.AddRange(notifications);
        await db.SaveChangesAsync(cancellationToken);

        foreach (var seat in changedSeats)
        {
            await _seatsHub.Clients.Group(SeatsHub.GetTripGroup(seat.RunId))
                .SendAsync("SeatStateChanged", new
                {
                    seatId = seat.SeatId,
                    carriageNumber = seat.CarriageNumber,
                    state = "Available"
                }, cancellationToken);
        }

        foreach (var notification in notifications)
        {
            await _notificationsHub.Clients.Group(NotificationsHub.GetUserGroup(notification.UserId))
                .SendAsync("NotificationReceived", new
                {
                    notification.Id,
                    type = notification.Type.ToString(),
                    title = notification.TitleEn,
                    body = notification.BodyEn,
                    notification.TicketId,
                    notification.TrainRunId
                }, cancellationToken);
        }
    }
}
