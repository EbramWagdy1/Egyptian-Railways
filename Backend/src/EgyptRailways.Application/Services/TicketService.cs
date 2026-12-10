using EgyptRailways.Application.DTOs.TicketDTOs;
using EgyptRailways.Application.DTOs.TravelDTOs;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Loyalty;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using System.Data;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Application.Services;

public sealed class TicketService
{
    private static readonly TicketStatus[] ActiveTicketStatuses =
        [TicketStatus.PendingActivation, TicketStatus.Activated];

    private readonly AppDbContext _db;
    private readonly TravelService _travelService;

    public TicketService(AppDbContext db, TravelService travelService)
    {
        _db = db;
        _travelService = travelService;
    }

    public async Task<PageDto<BookingSummaryDto>> GetBookingsAsync(
        Guid userId,
        string status,
        int page,
        int pageSize)
    {
        if (string.IsNullOrWhiteSpace(status))
            throw new TravelException(400, "InvalidStatus", "Status must be upcoming, completed, or cancelled.");
        var normalizedStatus = status.ToLowerInvariant();
        if (normalizedStatus is not ("upcoming" or "completed" or "cancelled"))
            throw new TravelException(400, "InvalidStatus", "Status must be upcoming, completed, or cancelled.");
        if (page < 1 || pageSize < 1 || pageSize > 100 ||
            (long)(page - 1) * pageSize > int.MaxValue)
            throw new TravelException(400, "InvalidPagination", "Page must be positive and pageSize must be between 1 and 100.");

        var now = DateTime.UtcNow;
        var today = DateOnly.FromDateTime(now);
        var query = _db.Bookings.AsNoTracking()
            .Where(booking => booking.BookerUserId == userId);
        query = normalizedStatus switch
        {
            "upcoming" => query.Where(booking => booking.Status != BookingStatus.Cancelled &&
                booking.Tickets.Any(ticket =>
                    ActiveTicketStatuses.Contains(ticket.Status) &&
                    ticket.TrainRun.Status != TrainRunStatus.Completed &&
                    ticket.TrainRun.Status != TrainRunStatus.Cancelled &&
                    (ticket.TrainRun.TravelDate >= today ||
                     ticket.TrainRun.Status == TrainRunStatus.InProgress))),
            "completed" => query.Where(booking => booking.Status == BookingStatus.Completed ||
                booking.Tickets.Any(ticket =>
                    ticket.Status == TicketStatus.Completed ||
                    (ticket.TrainRun.Status == TrainRunStatus.Completed &&
                     ticket.Status != TicketStatus.Cancelled &&
                     ticket.Status != TicketStatus.AutoCancelled))),
            "cancelled" => query.Where(booking => booking.Status == BookingStatus.Cancelled ||
                booking.Tickets.Any(ticket =>
                    ticket.Status == TicketStatus.Cancelled ||
                    ticket.Status == TicketStatus.AutoCancelled)),
            _ => query
        };
        var totalCount = await query.CountAsync();
        var bookings = await query
            .OrderByDescending(booking => booking.CreatedAtUtc)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .AsSplitQuery()
            .Include(booking => booking.Tickets).ThenInclude(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .Include(booking => booking.Tickets).ThenInclude(ticket => ticket.FromStop).ThenInclude(stop => stop.Station)
            .Include(booking => booking.Tickets).ThenInclude(ticket => ticket.ToStop).ThenInclude(stop => stop.Station)
            .Include(booking => booking.Tickets).ThenInclude(ticket => ticket.TrainRun)
                .ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(booking => booking.Tickets).ThenInclude(ticket => ticket.TrainRun)
                .ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .ToListAsync();

        var selected = bookings
            .Select(booking => new
            {
                Booking = booking,
                Tickets = booking.Tickets.Where(ticket => MatchesStatus(booking, ticket, normalizedStatus, now)).ToList()
            })
            .Where(item => item.Tickets.Count != 0)
            .ToList();

        var returnSuggestions = normalizedStatus == "upcoming"
            ? await _travelService.GetReturnSuggestionsAsync(selected.Select(item =>
                (item.Booking.Id, item.Tickets[0].TrainRun, item.Tickets[0])).ToList())
            : null;
        var result = new List<BookingSummaryDto>(selected.Count);
        foreach (var item in selected)
        {
            var firstTicket = item.Tickets[0];
            var run = firstTicket.TrainRun;
            var from = firstTicket.FromStop;
            var to = firstTicket.ToStop;
            ReturnSuggestionDto? suggestion = null;
            if (normalizedStatus == "upcoming")
            {
                returnSuggestions!.TryGetValue(item.Booking.Id, out suggestion);
                if (suggestion?.SuggestedTripRunId == null)
                    suggestion = null;
            }

            result.Add(new BookingSummaryDto(
                item.Booking.Reference,
                normalizedStatus.Equals("cancelled", StringComparison.Ordinal) ? "Cancelled" :
                    normalizedStatus.Equals("completed", StringComparison.Ordinal) ? "Completed" : "Upcoming",
                run.Id,
                run.TrainSchedule.Train.Number,
                run.TrainSchedule.Train.Name,
                from.Station.NameEn,
                to.Station.NameEn,
                TravelService.GetDepartureDateTime(run, from),
                TravelService.GetArrivalDateTime(run, to),
                item.Tickets.Select(ticket => new BookingTicketSummaryDto(
                    ticket.Id,
                    ticket.Status.ToString(),
                    ticket.Seat.Carriage.Number,
                    ticket.Seat.Number)).ToList(),
                suggestion));
        }

        return new PageDto<BookingSummaryDto>(result, page, pageSize, totalCount);
    }

    public async Task<IReadOnlyList<FineDto>> GetFinesAsync(Guid userId, string status)
    {
        if (string.IsNullOrWhiteSpace(status))
            throw new TravelException(400, "InvalidStatus", "Fine status must be outstanding, settled, or all.");
        var normalizedStatus = status.ToLowerInvariant();
        if (normalizedStatus is not ("outstanding" or "settled" or "all"))
            throw new TravelException(400, "InvalidStatus", "Fine status must be outstanding, settled, or all.");

        var query = _db.Fines.AsNoTracking().Where(fine => fine.UserId == userId);
        if (normalizedStatus == "outstanding")
            query = query.Where(fine => !fine.IsSettled);
        else if (normalizedStatus == "settled")
            query = query.Where(fine => fine.IsSettled);

        var fines = await query
            .OrderBy(fine => fine.Ticket.TrainRun.TravelDate)
            .Select(fine => new
            {
                fine.Id,
                fine.Amount,
                fine.TicketId,
                fine.Reason,
                TravelDate = fine.Ticket.TrainRun.TravelDate,
                fine.Ticket.FromStop.DepartureTime,
                fine.Ticket.FromStop.ArrivalTime,
                fine.Ticket.FromStop.DepartureDayOffset,
                fine.Ticket.FromStop.ArrivalDayOffset
            })
            .ToListAsync();
        return fines.Select(fine => new FineDto(
            fine.Id,
            fine.Amount,
            fine.TicketId,
            TravelService.GetDepartureDateTime(
                fine.TravelDate,
                fine.DepartureTime,
                fine.ArrivalTime,
                fine.DepartureDayOffset,
                fine.ArrivalDayOffset),
            fine.Reason.ToString())).ToList();
    }

    public async Task<TicketDetailsDto> GetTicketAsync(Guid userId, Guid ticketId)
    {
        var ticket = await GetTicketQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == ticketId);
        EnsureTicketOwner(ticket, userId);
        return ToTicketDetails(ticket!);
    }

    public async Task<TicketCancellationPreviewDto> GetCancellationPreviewAsync(
        Guid userId,
        Guid ticketId,
        CancellationToken cancellationToken = default)
    {
        var ticket = await GetTicketQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
        EnsureTicketOwner(ticket, userId);
        EnsureCancellable(ticket!, DateTime.UtcNow);
        return new TicketCancellationPreviewDto(
            true,
            true,
            "Cancelling this ticket releases its seat for other passengers.",
            ToTicketDetails(ticket!));
    }

    public async Task<TicketCancellationResult> CancelTicketAsync(
        Guid userId,
        Guid ticketId,
        CancellationToken cancellationToken = default)
    {
        TicketCancellationResult result;
        try
        {
            await using (var transaction = await _db.Database.BeginTransactionAsync(
                IsolationLevel.Serializable,
                cancellationToken))
            {
                var ticket = await GetTicketQuery()
                    .AsSplitQuery()
                    .Include(item => item.Booking)
                        .ThenInclude(booking => booking.Tickets)
                    .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
                EnsureTicketOwner(ticket, userId);
                var now = DateTime.UtcNow;
                EnsureCancellable(ticket!, now);
                var tripRunId = ticket!.TrainRunId;
                var seatId = ticket.SeatId;
                var carriageNumber = ticket.Seat.Carriage.Number;
                ticket.Status = TicketStatus.Cancelled;
                ticket.CancellationReason = CancellationReason.UserRequested;
                ticket.CancelledAtUtc = now;

                var booking = ticket.Booking;
                if (booking.Tickets.All(item =>
                        item.Status is TicketStatus.Completed or TicketStatus.Cancelled or TicketStatus.AutoCancelled))
                {
                    booking.Status = booking.Tickets.Any(item => item.Status == TicketStatus.Completed)
                        ? BookingStatus.Completed
                        : BookingStatus.Cancelled;
                    if (booking.Status == BookingStatus.Cancelled)
                        booking.CancelledAtUtc ??= now;
                }

                var notifications = await CreateSeatAvailableNotificationsAsync(tripRunId, cancellationToken);
                _db.Notifications.AddRange(notifications);
                try
                {
                    await _db.SaveChangesAsync(cancellationToken);
                    await transaction.CommitAsync(cancellationToken);
                }
                catch (DbUpdateConcurrencyException)
                {
                    await transaction.RollbackAsync(cancellationToken);
                    _db.ChangeTracker.Clear();
                    throw;
                }

                var cancellation = new TicketCancellationDto(
                    ToTicketDetails(ticket),
                    CancellationReason.UserRequested.ToString(),
                    true);
                result = new TicketCancellationResult(
                    cancellation,
                    tripRunId,
                    seatId,
                    carriageNumber,
                    notifications.Select(ToNotificationDto).ToList());
            }
        }
        catch (DbUpdateConcurrencyException)
        {
            var currentStatus = await _db.Tickets.AsNoTracking()
                .Where(item => item.Id == ticketId)
                .Select(item => (TicketStatus?)item.Status)
                .SingleOrDefaultAsync(cancellationToken);
            if (currentStatus is TicketStatus.Cancelled or TicketStatus.AutoCancelled)
                throw new TravelException(409, "AlreadyCancelled", "This ticket has already been cancelled.");
            throw;
        }

        return result;
    }

    public async Task<TicketRatingDto> GetRatingAsync(Guid userId, Guid ticketId)
    {
        var ticket = await _db.Tickets.AsNoTracking()
            .Include(item => item.Booking)
            .Include(item => item.Rating)
            .SingleOrDefaultAsync(item => item.Id == ticketId);
        EnsureTicketOwner(ticket, userId);
        if (ticket!.Rating == null)
            throw new TravelException(404, "RatingNotFound", "Rating not found.");
        return new TicketRatingDto(ticket.Rating.Stars);
    }

    public async Task<TicketRatingSubmissionDto> SubmitRatingAsync(
        Guid userId,
        Guid ticketId,
        SubmitTicketRatingRequest request)
    {
        if (request.Stars == 0)
            throw new TravelException(400, "StarsRequired", "Choose a rating from 1 to 5 stars.");
        if (request.Stars > 5)
            throw new TravelException(400, "InvalidStars", "A rating must be between 1 and 5 stars.");

        var tags = ParseRatingTags(request.Tags);
        await using var transaction = await _db.Database.BeginTransactionAsync(IsolationLevel.Serializable);
        var ticket = await _db.Tickets
            .Include(item => item.Booking)
            .Include(item => item.Rating)
            .SingleOrDefaultAsync(item => item.Id == ticketId);
        EnsureTicketOwner(ticket, userId);

        if (ticket!.Status != TicketStatus.Completed)
            throw new TravelException(422, "TripNotCompleted", "Only completed trips can be rated.");
        if (ticket.Rating != null)
            throw new TravelException(409, "AlreadyRated", "This ticket has already been rated.");

        var rating = new TripRating
        {
            TicketId = ticketId,
            UserId = userId,
            Stars = request.Stars,
            Tags = tags,
            Comment = string.IsNullOrWhiteSpace(request.Comment) ? null : request.Comment.Trim()
        };
        var account = await _db.LoyaltyAccounts.SingleOrDefaultAsync(item => item.UserId == userId);
        if (account == null)
        {
            account = new LoyaltyAccount { UserId = userId };
            _db.LoyaltyAccounts.Add(account);
        }

        account.Points += 5;
        account.LifetimePoints += 5;
        account.UpdateTier();
        _db.TripRatings.Add(rating);
        _db.PointTransactions.Add(new PointTransaction
        {
            UserId = userId,
            Points = 5,
            Reason = PointReason.TripRating,
            ReferenceId = rating.Id.ToString("N")
        });

        try
        {
            await _db.SaveChangesAsync();
            await transaction.CommitAsync();
        }
        catch (DbUpdateException)
        {
            await transaction.RollbackAsync();
            _db.ChangeTracker.Clear();
            if (await _db.TripRatings.AsNoTracking().AnyAsync(item => item.TicketId == ticketId))
                throw new TravelException(409, "AlreadyRated", "This ticket has already been rated.");
            throw;
        }

        var selectedTags = Enum.GetValues<RatingTags>()
            .Where(tag => tag != RatingTags.None && tags.HasFlag(tag))
            .Select(tag => tag.ToString())
            .ToArray();
        return new TicketRatingSubmissionDto(request.Stars, selectedTags, 5);
    }

    public async Task<TicketDetailsDto> EnsureShareableTicketAsync(Guid userId, Guid ticketId)
    {
        var ticket = await GetTicketQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == ticketId);
        EnsureTicketOwner(ticket, userId);
        if (ticket!.Status is TicketStatus.Cancelled or TicketStatus.AutoCancelled)
            throw new TravelException(422, "TicketCancelled", "A cancelled ticket cannot be shared.");
        return ToTicketDetails(ticket);
    }

    public async Task<SharedTicketDto> GetSharedTicketAsync(Guid ticketId)
    {
        var ticket = await GetTicketQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == ticketId);
        if (ticket == null)
            throw new TravelException(404, "TicketNotFound", "Ticket not found.");
        if (ticket.Status is TicketStatus.Cancelled or TicketStatus.AutoCancelled)
            throw new TravelException(422, "TicketCancelled", "This ticket is no longer valid.");

        return new SharedTicketDto(
            ticket.Status.ToString(),
            ticket.TrainRun.TrainSchedule.Train.Number,
            ticket.TrainRun.TrainSchedule.Train.Name,
            ticket.Seat.Carriage.Number,
            ticket.Seat.Number,
            ticket.FromStop.Station.NameEn,
            ticket.ToStop.Station.NameEn,
            TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop),
            ticket.PassengerFullName);
    }

    public async Task<TicketSeatChangeResult> ChangeSeatAsync(Guid userId, Guid ticketId, Guid seatId)
    {
        await using var transaction = await _db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable);
        var ticket = await GetTicketQuery()
            .SingleOrDefaultAsync(item => item.Id == ticketId);
        EnsureTicketOwner(ticket, userId);
        if (ticket!.Status == TicketStatus.Activated)
            throw new TravelException(422, "TicketActivated", "An activated ticket cannot change seats.");
        if (ticket.Status != TicketStatus.PendingActivation)
            throw new TravelException(422, "TicketNotEditable", "This ticket cannot change seats.");

        var departure = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
        var cutoff = departure.AddMinutes(-30);
        if (DateTime.UtcNow >= cutoff)
            throw new TravelException(422, "CutoffPassed", "The activation cutoff has passed.");

        var destinationSeat = await _db.Seats.Include(seat => seat.Carriage)
            .SingleOrDefaultAsync(seat => seat.Id == seatId &&
                seat.Carriage.TrainId == ticket.TrainRun.TrainSchedule.TrainId);
        if (destinationSeat == null)
            throw new TravelException(409, "SeatUnavailable", "The selected seat is not available on this train.");
        if (destinationSeat.Carriage.Class != ticket.Seat.Carriage.Class)
            throw new TravelException(409, "SeatUnavailable", "Seat changes must remain in the same carriage class.");
        if (ticket.SeatId == seatId)
            return new TicketSeatChangeResult(
                ToTicketDetails(ticket),
                ticket.TrainRunId,
                ticket.SeatId,
                ticket.SeatId,
                ticket.Seat.Carriage.Number);

        var fromSequence = ticket.FromStop.Sequence;
        var toSequence = ticket.ToStop.Sequence;
        var hasBooking = await _db.Tickets.AsNoTracking().AnyAsync(other =>
            other.Id != ticket.Id &&
            other.TrainRunId == ticket.TrainRunId &&
            other.SeatId == seatId &&
            ActiveTicketStatuses.Contains(other.Status) &&
            other.FromStop.Sequence < toSequence &&
            fromSequence < other.ToStop.Sequence);
        var holds = await _db.SeatHolds.AsNoTracking()
            .Where(hold => hold.TrainRunId == ticket.TrainRunId &&
                hold.SeatId == seatId &&
                hold.ExpiresAtUtc > DateTime.UtcNow)
            .ToListAsync();
        var routeStops = ticket.TrainRun.TrainSchedule.Route.Stops;
        var hasHold = holds.Any(hold =>
        {
            if (!hold.FromRouteStopId.HasValue || !hold.ToRouteStopId.HasValue)
                return true;
            var holdFrom = routeStops.FirstOrDefault(stop => stop.Id == hold.FromRouteStopId)?.Sequence;
            var holdTo = routeStops.FirstOrDefault(stop => stop.Id == hold.ToRouteStopId)?.Sequence;
            return !holdFrom.HasValue || !holdTo.HasValue ||
                (holdFrom.Value < toSequence && fromSequence < holdTo.Value);
        });
        if (hasBooking || hasHold)
            throw new TravelException(409, "SeatUnavailable", "The selected seat is no longer available.");

        var oldSeatId = ticket.SeatId;
        var oldCarriageNumber = ticket.Seat.Carriage.Number;
        ticket.SeatId = destinationSeat.Id;
        ticket.Seat = destinationSeat;
        await _db.SaveChangesAsync();
        await transaction.CommitAsync();

        var updated = await GetTicketQuery().AsNoTracking().SingleAsync(item => item.Id == ticketId);
        return new TicketSeatChangeResult(
            ToTicketDetails(updated),
            updated.TrainRunId,
            updated.SeatId,
            oldSeatId,
            oldCarriageNumber);
    }

    public async Task<SeatAlertDto> CreateSeatAlertAsync(Guid userId, Guid tripRunId)
    {
        var run = await _travelService.GetRunAsync(tripRunId);
        var routeStops = run.TrainSchedule.Route.Stops.OrderBy(stop => stop.Sequence).ToList();
        if (run.Status != TrainRunStatus.Scheduled || routeStops.Count < 2 ||
            TravelService.GetDepartureDateTime(run, routeStops[0]) <= DateTime.UtcNow)
            throw new TravelException(422, "TripNotBookable", "This trip is not available for seat alerts.");

        var seatIds = run.TrainSchedule.Train.Carriages.SelectMany(carriage => carriage.Seats)
            .Select(seat => seat.Id).ToList();
        if (seatIds.Count == 0)
            throw new TravelException(422, "TripNotBookable", "This trip has no seats available for monitoring.");
        var bookedSeatIds = await _db.Tickets.AsNoTracking()
            .Where(ticket => ticket.TrainRunId == tripRunId && ActiveTicketStatuses.Contains(ticket.Status))
            .Select(ticket => ticket.SeatId)
            .Distinct()
            .ToListAsync();
        var heldSeatIds = await _db.SeatHolds.AsNoTracking()
            .Where(hold => hold.TrainRunId == tripRunId && hold.ExpiresAtUtc > DateTime.UtcNow)
            .Select(hold => hold.SeatId)
            .Distinct()
            .ToListAsync();
        var unavailable = bookedSeatIds.Concat(heldSeatIds).ToHashSet();
        if (seatIds.Any(seatId => !unavailable.Contains(seatId)))
            throw new TravelException(409, "SeatsAvailable", "Seats are currently available on this trip.");

        var alert = await _db.SeatAlerts.SingleOrDefaultAsync(item =>
            item.UserId == userId && item.TrainRunId == tripRunId);
        if (alert == null)
        {
            alert = new SeatAlert { UserId = userId, TrainRunId = tripRunId };
            _db.SeatAlerts.Add(alert);
            await _db.SaveChangesAsync();
        }
        return new SeatAlertDto(alert.Id, alert.TrainRunId);
    }

    public async Task DeleteSeatAlertAsync(Guid userId, Guid tripRunId)
    {
        var alert = await _db.SeatAlerts.SingleOrDefaultAsync(item =>
            item.UserId == userId && item.TrainRunId == tripRunId);
        if (alert == null)
            return;
        _db.SeatAlerts.Remove(alert);
        await _db.SaveChangesAsync();
    }

    public async Task<IReadOnlyList<NotificationDto>> NotifySeatAvailableAsync(
        Guid tripRunId,
        CancellationToken cancellationToken = default)
    {
        var notifications = await CreateSeatAvailableNotificationsAsync(tripRunId, cancellationToken);
        if (notifications.Count == 0)
            return [];

        _db.Notifications.AddRange(notifications);
        await _db.SaveChangesAsync(cancellationToken);
        return notifications.Select(ToNotificationDto).ToList();
    }

    public static NotificationDto ToNotificationDto(Notification notification) => new(
        notification.Id,
        notification.UserId,
        notification.Type.ToString(),
        notification.TitleEn,
        notification.BodyEn,
        notification.TicketId,
        notification.TrainRunId,
        notification.IsRead,
        notification.CreatedAtUtc);

    private async Task<List<Notification>> CreateSeatAvailableNotificationsAsync(
        Guid tripRunId,
        CancellationToken cancellationToken)
    {
        var userIds = await _db.SeatAlerts.AsNoTracking()
            .Where(alert => alert.TrainRunId == tripRunId)
            .Select(alert => alert.UserId)
            .Distinct()
            .ToListAsync(cancellationToken);

        return userIds.Select(userId => new Notification
        {
            UserId = userId,
            Type = NotificationType.SeatAvailable,
            TitleAr = "مقعد متاح",
            TitleEn = "A seat is available",
            BodyAr = "أصبح هناك مقعد متاح في رحلة تتابعها.",
            BodyEn = "A seat has become available on a trip you are watching.",
            TrainRunId = tripRunId
        }).ToList();
    }

    private IQueryable<Ticket> GetTicketQuery() =>
        _db.Tickets
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .Include(ticket => ticket.FromStop).ThenInclude(stop => stop.Station)
            .Include(ticket => ticket.ToStop).ThenInclude(stop => stop.Station)
            .Include(ticket => ticket.Rating);

    private static bool MatchesStatus(
        BookingEntity booking,
        Ticket ticket,
        string status,
        DateTime now)
    {
        return status switch
        {
            "upcoming" => booking.Status != BookingStatus.Cancelled &&
                ActiveTicketStatuses.Contains(ticket.Status) &&
                TravelService.GetArrivalDateTime(ticket.TrainRun, ticket.ToStop) > now,
            "completed" => ticket.Status == TicketStatus.Completed ||
                (ticket.TrainRun.Status == TrainRunStatus.Completed &&
                 ticket.Status is not (TicketStatus.Cancelled or TicketStatus.AutoCancelled)),
            "cancelled" => booking.Status == BookingStatus.Cancelled ||
                ticket.Status is TicketStatus.Cancelled or TicketStatus.AutoCancelled,
            _ => false
        };
    }

    private static void EnsureTicketOwner(Ticket? ticket, Guid userId)
    {
        if (ticket == null)
            throw new TravelException(404, "TicketNotFound", "Ticket not found.");
        if (ticket.Booking.BookerUserId != userId)
            throw new TravelException(403, "NotTicketOwner", "You cannot access another passenger's ticket.");
    }

    private static void EnsureCancellable(Ticket ticket, DateTime now)
    {
        if (ticket.Status is TicketStatus.Cancelled or TicketStatus.AutoCancelled)
            throw new TravelException(409, "AlreadyCancelled", "This ticket has already been cancelled.");
        if (ticket.Status == TicketStatus.Activated)
            throw new TravelException(422, "TicketActivated", "An activated ticket cannot be cancelled.");
        if (ticket.Status == TicketStatus.Completed || ticket.TrainRun.Status == TrainRunStatus.Completed)
            throw new TravelException(422, "TicketNotCancellable", "A completed trip cannot be cancelled.");
        if (ticket.Status != TicketStatus.PendingActivation)
            throw new TravelException(422, "TicketNotCancellable", "This ticket cannot be cancelled.");

        var cutoff = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop).AddMinutes(-30);
        if (now >= cutoff)
        {
            throw new TravelException(
                422,
                "CutoffPassed",
                "Tickets can only be cancelled more than 30 minutes before departure.",
                new
                {
                    canCancel = false,
                    warning = "The cancellation cutoff has passed."
                });
        }
    }

    private static RatingTags ParseRatingTags(IReadOnlyList<string>? values)
    {
        var tags = RatingTags.None;
        if (values == null)
            return tags;

        foreach (var value in values)
        {
            var tag = Enum.GetValues<RatingTags>().FirstOrDefault(candidate =>
                candidate != RatingTags.None &&
                candidate.ToString().Equals(value?.Trim(), StringComparison.OrdinalIgnoreCase));
            if (tag == RatingTags.None)
                throw new TravelException(400, "InvalidTag", $"'{value}' is not a supported rating tag.");
            tags |= tag;
        }

        return tags;
    }

    private static TicketDetailsDto ToTicketDetails(Ticket ticket)
    {
        var departure = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
        return new TicketDetailsDto(
            ticket.Id,
            ticket.Booking.Reference,
            ticket.Status.ToString(),
            ticket.QrToken,
            ticket.TrainRun.TrainSchedule.Train.Number,
            ticket.TrainRun.TrainSchedule.Train.Name,
            ticket.Seat.Carriage.Number,
            ticket.Seat.Number,
            ticket.FromStop.Station.NameEn,
            ticket.ToStop.Station.NameEn,
            departure,
            departure.AddMinutes(-30),
            ticket.PassengerFullName,
            ticket.Rating == null ? null : new TicketRatingDto(ticket.Rating.Stars));
    }
}
