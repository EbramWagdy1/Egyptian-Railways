using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using System.Linq.Expressions;
using EgyptRailways.Application.DTOs.TravelDTOs;
using EgyptRailways.Domain.Entities;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Network;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using BookingEntity = EgyptRailways.Domain.Entities.Booking.Booking;

namespace EgyptRailways.Application.Services;

public sealed class TravelService
{
    private readonly record struct ReturnRunWindow(
        DateOnly Start,
        DateOnly End,
        Guid FromStationId,
        Guid ToStationId);

    public const string BookingTermsVersion = "1";
    public static readonly TimeSpan SeatHoldDuration = TimeSpan.FromMinutes(5);
    public const int MaximumHeldSeats = 4;

    private readonly AppDbContext _db;

    public TravelService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<HomeDto> GetHomeAsync(Guid userId, bool allFrequentTrips = false)
    {
        var upcoming = await _db.Tickets
            .AsNoTracking()
            .AsSplitQuery()
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .Where(ticket => ticket.Booking.BookerUserId == userId &&
                (ticket.Status == TicketStatus.PendingActivation || ticket.Status == TicketStatus.Activated))
            .ToListAsync();

        var nextTicket = upcoming
            .Where(ticket => GetArrivalDateTime(ticket.TrainRun, GetStop(ticket.TrainRun, ticket.ToRouteStopId)!) > DateTime.UtcNow)
            .OrderBy(ticket => GetDepartureDateTime(ticket.TrainRun, GetStop(ticket.TrainRun, ticket.FromRouteStopId)!))
            .FirstOrDefault();

        HomeNextTripDto? nextTrip = null;
        if (nextTicket != null)
        {
            var from = GetStop(nextTicket.TrainRun, nextTicket.FromRouteStopId)!;
            var to = GetStop(nextTicket.TrainRun, nextTicket.ToRouteStopId)!;
            nextTrip = new HomeNextTripDto(
                nextTicket.TrainRunId,
                nextTicket.TrainRun.TrainSchedule.Train.Number,
                nextTicket.TrainRun.TrainSchedule.Train.Name,
                from.Station.NameEn,
                to.Station.NameEn,
                GetDepartureDateTime(nextTicket.TrainRun, from),
                GetArrivalDateTime(nextTicket.TrainRun, to),
                nextTicket.Seat.Carriage.Number,
                nextTicket.Seat.Number,
                nextTicket.Booking.Reference,
                nextTicket.TrainRun.Status.ToString(),
                GetDepartureDateTime(nextTicket.TrainRun, from));
        }

        var frequent = await GetFrequentTripsAsync(userId, true);
        var fines = await _db.Fines.Where(fine => fine.UserId == userId && !fine.IsSettled)
            .SumAsync(fine => (decimal?)fine.Amount) ?? 0m;
        var unreadCount = await _db.Notifications.CountAsync(notification =>
            notification.UserId == userId && !notification.IsRead);

        return new HomeDto(
            nextTrip,
            allFrequentTrips ? frequent : frequent.Take(3).ToList(),
            fines,
            unreadCount);
    }

    public async Task<IReadOnlyList<StationDto>> GetStationsAsync(
        string? search,
        string? region,
        Guid? routeFrom,
        Guid? routeTo)
    {
        if (!string.IsNullOrWhiteSpace(region) &&
            !new[] { "All", "Delta", "UpperEgypt", "Cairo" }.Contains(region, StringComparer.OrdinalIgnoreCase))
            throw new TravelException(400, "InvalidRegion", "The specified region is not supported.");

        var stations = await _db.Stations.AsNoTracking().Where(station => station.IsActive)
            .OrderBy(station => station.NameEn).ToListAsync();

        if (!string.IsNullOrWhiteSpace(search))
        {
            stations = stations.Where(station =>
                station.NameAr.Contains(search, StringComparison.OrdinalIgnoreCase) ||
                station.NameEn.Contains(search, StringComparison.OrdinalIgnoreCase) ||
                station.Code.Contains(search, StringComparison.OrdinalIgnoreCase)).ToList();
        }

        if (!string.IsNullOrWhiteSpace(region) && !region.Equals("All", StringComparison.OrdinalIgnoreCase))
            stations = stations.Where(station => station.Region.Equals(region, StringComparison.OrdinalIgnoreCase)).ToList();

        var serviceStations = new HashSet<Guid>();
        if (routeFrom.HasValue && routeTo.HasValue)
        {
            serviceStations = await FindStationsWithServiceAsync(routeFrom.Value, routeTo.Value);
        }

        return stations.Select(station => new StationDto(
            station.Id,
            station.Code,
            station.NameAr,
            station.NameEn,
            station.Region,
            routeFrom.HasValue && routeTo.HasValue && serviceStations.Contains(station.Id))).ToList();
    }

    public async Task<IReadOnlyList<TicketWindowDto>> GetStationWindowsAsync(
        Guid stationId,
        CancellationToken cancellationToken)
    {
        if (!await _db.Stations.AnyAsync(
                station => station.Id == stationId && station.IsActive,
                cancellationToken))
            throw new TravelException(404, "StationNotFound", "Station not found.");

        return await _db.TicketWindows.AsNoTracking()
            .Where(window => window.StationId == stationId)
            .OrderBy(window => window.Number)
            .Select(window => new TicketWindowDto(window.Id, window.Number, window.IsActive))
            .ToListAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<TripAvailabilityDto>> GetAvailabilityAsync(
        Guid fromStationId,
        Guid toStationId,
        string month)
    {
        if (!DateOnly.TryParseExact(month, "yyyy-MM", out var parsedMonth))
            throw new TravelException(400, "InvalidMonth", "Month must use the yyyy-MM format.");
        await EnsureStationsAsync(fromStationId, toStationId);

        var start = new DateOnly(parsedMonth.Year, parsedMonth.Month, 1);
        var end = start.AddMonths(1);
        var runs = await GetRoutingRunsAsync(start, end);
        var fareRules = await GetFareRulesAsync(fromStationId, toStationId, end);
        var runsByDate = runs.GroupBy(run => run.TravelDate)
            .ToDictionary(group => group.Key, group => group.ToList());
        var results = new List<TripAvailabilityDto>();

        for (var date = start; date < end; date = date.AddDays(1))
        {
            var matching = runsByDate.TryGetValue(date, out var runsOnDate)
                ? runsOnDate.Where(run => GetSegment(run, fromStationId, toStationId) != null).ToList()
                : [];
            var lowestPrice = matching
                .SelectMany(run => GetPrices(fareRules, run.TravelDate).Values)
                .Cast<decimal?>()
                .Min();
            results.Add(new TripAvailabilityDto(date, matching.Count != 0, lowestPrice));
        }

        return results;
    }

    public async Task<IReadOnlyList<TripDto>> SearchTripsAsync(
        Guid fromStationId,
        Guid toStationId,
        DateOnly date,
        int passengerCount,
        string? carriageClass)
    {
        if (fromStationId == toStationId)
            throw new TravelException(400, "SameStation", "Origin and destination must be different.");
        if (date < DateOnly.FromDateTime(DateTime.UtcNow))
            throw new TravelException(422, "DateInPast", "Travel date cannot be in the past.");
        if (passengerCount < 1 || passengerCount > MaximumHeldSeats)
            throw new TravelException(400, "InvalidPassengerCount", $"Passenger count must be between 1 and {MaximumHeldSeats}.");

        if (carriageClass != null && !Enum.TryParse<CarriageClass>(carriageClass, true, out _))
            throw new TravelException(400, "InvalidClass", "The specified carriage class is not supported.");
        await EnsureStationsAsync(fromStationId, toStationId);

        var runs = await GetSearchableRunsAsync(date, date.AddDays(1));
        var fareRules = await GetFareRulesAsync(fromStationId, toStationId, date.AddDays(1));
        var segments = new Dictionary<Guid, (RouteStop From, RouteStop To)>();
        foreach (var run in runs)
        {
            var segment = GetSegment(run, fromStationId, toStationId);
            if (segment != null)
                segments.Add(run.Id, segment.Value);
        }
        var availableSeatCounts = await GetAvailableSeatCountsAsync(runs, segments);
        var results = new List<TripDto>();
        foreach (var run in runs)
        {
            if (!segments.TryGetValue(run.Id, out var segment))
                continue;
            var departure = GetDepartureDateTime(run, segment.From);
            var arrival = GetArrivalDateTime(run, segment.To);
            var classes = new List<TripClassDto>();

            foreach (var (className, price) in GetPrices(fareRules, run.TravelDate))
            {
                if (carriageClass != null && !className.ToString().Equals(carriageClass, StringComparison.OrdinalIgnoreCase))
                    continue;
                var seats = availableSeatCounts.TryGetValue((run.Id, className), out var availableSeats)
                    ? availableSeats
                    : 0;
                classes.Add(new TripClassDto(className.ToString(), seats, price));
            }

            var isBookable = run.Status == TrainRunStatus.Scheduled &&
                departure > DateTime.UtcNow && classes.Any(result => result.SeatsAvailable >= passengerCount);
            results.Add(new TripDto(
                run.Id,
                run.TrainSchedule.Train.Number,
                run.TrainSchedule.Train.Name,
                departure,
                arrival,
                classes,
                run.Status.ToString(),
                isBookable));
        }

        return results.OrderBy(result => result.Departure).ToList();
    }

    public async Task<IReadOnlyList<CarriageDto>> GetCarriagesAsync(Guid runId, Guid fromStationId, Guid toStationId)
    {
        var run = await GetRunAsync(runId);
        var segment = GetSegment(run, fromStationId, toStationId);
        if (segment == null)
            throw new TravelException(400, "InvalidRouteSegment", "The stations are not in travel order on this trip.");

        return run.TrainSchedule.Train.Carriages.OrderBy(carriage => carriage.Number)
            .Select(carriage => new CarriageDto(carriage.Number, carriage.Class.ToString(), carriage.Seats.Count))
            .ToList();
    }

    public async Task<IReadOnlyList<SeatDto>> GetSeatsAsync(
        Guid runId,
        int carriageNumber,
        Guid fromStationId,
        Guid toStationId,
        Guid? userId)
    {
        var run = await GetRunAsync(runId);
        var segment = GetSegment(run, fromStationId, toStationId);
        if (segment == null)
            throw new TravelException(400, "InvalidRouteSegment", "The stations are not in travel order on this trip.");

        var carriage = run.TrainSchedule.Train.Carriages.SingleOrDefault(item => item.Number == carriageNumber);
        if (carriage == null)
            throw new TravelException(404, "CarriageNotFound", "Carriage not found.");

        var carriageSeatIds = carriage.Seats.Select(seat => seat.Id).ToArray();
        var tickets = await _db.Tickets.AsNoTracking()
            .Where(ticket => ticket.TrainRunId == runId &&
                carriageSeatIds.Contains(ticket.SeatId) &&
                (ticket.Status == TicketStatus.PendingActivation || ticket.Status == TicketStatus.Activated))
            .Select(ticket => new
            {
                ticket.SeatId,
                FromSequence = ticket.FromStop.Sequence,
                ToSequence = ticket.ToStop.Sequence
            })
            .ToListAsync();
        var holds = await _db.SeatHolds.AsNoTracking()
            .Where(hold => hold.TrainRunId == runId &&
                carriageSeatIds.Contains(hold.SeatId) &&
                hold.ExpiresAtUtc > DateTime.UtcNow)
            .ToListAsync();
        var bookedSeatIds = tickets
            .Where(ticket => Overlaps(
                ticket.FromSequence,
                ticket.ToSequence,
                segment.Value.From.Sequence,
                segment.Value.To.Sequence))
            .Select(ticket => ticket.SeatId)
            .ToHashSet();
        var overlappingHolds = holds
            .Where(hold => HoldOverlaps(
                run,
                hold,
                segment.Value.From.Sequence,
                segment.Value.To.Sequence))
            .GroupBy(hold => hold.SeatId)
            .ToDictionary(group => group.Key, group => group.First());

        return carriage.Seats.OrderBy(seat => seat.Number).Select(seat =>
        {
            var booked = bookedSeatIds.Contains(seat.Id);
            var hasHold = overlappingHolds.TryGetValue(seat.Id, out var hold);
            var state = booked ? "Booked" : !hasHold ? "Available" :
                userId == hold!.UserId ? "Mine" : "Held";
            return new SeatDto(seat.Id, seat.Number, seat.IsWindow, state);
        }).ToList();
    }

    public async Task<IReadOnlyList<SeatHoldDto>> CreateSeatHoldsAsync(
        Guid userId,
        Guid runId,
        IReadOnlyList<Guid> seatIds,
        Guid fromStationId,
        Guid toStationId)
    {
        var cashierProfile = await _db.StaffMembers.AsNoTracking()
            .SingleOrDefaultAsync(staff =>
                staff.UserId == userId &&
                staff.Role == StaffRole.Cashier);
        if (cashierProfile != null &&
            !await _db.CashierShifts.AnyAsync(shift =>
                shift.CashierUserId == userId &&
                shift.ClosedAtUtc == null))
            throw new TravelException(409, "NoOpenShift", "There is no open shift for this cashier.");

        if (seatIds == null || seatIds.Count == 0 || seatIds.Count > MaximumHeldSeats ||
            seatIds.Distinct().Count() != seatIds.Count)
            throw new TravelException(422, "HoldLimitExceeded", $"Select between 1 and {MaximumHeldSeats} different seats.");

        await using var transaction = await _db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable);
        var run = await GetRunAsync(runId);
        var segment = GetSegment(run, fromStationId, toStationId);
        if (segment == null)
            throw new TravelException(400, "InvalidRouteSegment", "The stations are not in travel order on this trip.");
        if (run.Status != TrainRunStatus.Scheduled || GetDepartureDateTime(run, segment.Value.From) <= DateTime.UtcNow)
            throw new TravelException(422, "TripNotBookable", "This trip is not available for booking.");

        var seats = await _db.Seats.Include(seat => seat.Carriage)
            .Where(seat => seatIds.Contains(seat.Id) && seat.Carriage.TrainId == run.TrainSchedule.TrainId)
            .ToListAsync();
        if (seats.Count != seatIds.Count)
            throw new TravelException(409, "SeatUnavailable", "One or more selected seats are unavailable.", seatIds.Except(seats.Select(seat => seat.Id)).ToList());

        var booked = await _db.Tickets.Include(ticket => ticket.FromStop).Include(ticket => ticket.ToStop)
            .Where(ticket => ticket.TrainRunId == runId &&
                seatIds.Contains(ticket.SeatId) &&
                (ticket.Status == TicketStatus.PendingActivation || ticket.Status == TicketStatus.Activated))
            .ToListAsync();
        var holds = await _db.SeatHolds.Where(hold => hold.TrainRunId == runId &&
            seatIds.Contains(hold.SeatId) && hold.ExpiresAtUtc > DateTime.UtcNow).ToListAsync();
        var unavailable = seatIds.Where(seatId =>
            booked.Any(ticket => ticket.SeatId == seatId && Overlaps(ticket.FromStop.Sequence, ticket.ToStop.Sequence, segment.Value.From.Sequence, segment.Value.To.Sequence)) ||
            holds.Any(hold => hold.SeatId == seatId && HoldOverlaps(run, hold, segment.Value.From.Sequence, segment.Value.To.Sequence))).ToList();
        if (unavailable.Count != 0)
            throw new TravelException(409, "SeatUnavailable", "One or more selected seats are unavailable.", unavailable);

        var expiresAt = DateTime.UtcNow.Add(SeatHoldDuration);
        var newHolds = seats.Select(seat => new SeatHold
        {
            TrainRunId = runId,
            SeatId = seat.Id,
            UserId = userId,
            FromRouteStopId = segment.Value.From.Id,
            ToRouteStopId = segment.Value.To.Id,
            ExpiresAtUtc = expiresAt
        }).ToList();
        _db.SeatHolds.AddRange(newHolds);
        await _db.SaveChangesAsync();
        await transaction.CommitAsync();
        return newHolds.Select(hold => new SeatHoldDto(
            hold.Id,
            hold.SeatId,
            seats.Single(seat => seat.Id == hold.SeatId).Carriage.Number,
            hold.ExpiresAtUtc)).ToList();
    }

    public async Task<IReadOnlyList<SeatHoldDto>> ReleaseSeatHoldsAsync(
        Guid userId,
        Guid runId,
        IReadOnlyList<Guid> holdIds)
    {
        if (holdIds == null || holdIds.Count == 0)
            return [];
        var holds = await _db.SeatHolds.Include(hold => hold.Seat).ThenInclude(seat => seat.Carriage)
            .Where(hold => hold.UserId == userId && hold.TrainRunId == runId && holdIds.Contains(hold.Id))
            .ToListAsync();
        _db.SeatHolds.RemoveRange(holds);
        await _db.SaveChangesAsync();
        return holds.Select(hold => new SeatHoldDto(
            hold.Id,
            hold.SeatId,
            hold.Seat.Carriage.Number,
            hold.ExpiresAtUtc)).ToList();
    }

    public async Task<(Guid SeatId, int CarriageNumber)> DeleteSeatHoldAsync(Guid userId, Guid runId, Guid holdId)
    {
        var hold = await _db.SeatHolds.SingleOrDefaultAsync(item => item.Id == holdId && item.TrainRunId == runId);
        if (hold == null)
            throw new TravelException(404, "HoldNotFound", "Seat hold not found.");
        if (hold.UserId != userId)
            throw new TravelException(403, "NotHoldOwner", "You cannot release another passenger's seat hold.");
        var seat = await _db.Seats.Include(item => item.Carriage).SingleAsync(item => item.Id == hold.SeatId);
        _db.SeatHolds.Remove(hold);
        await _db.SaveChangesAsync();
        return (hold.SeatId, seat.Carriage.Number);
    }

    public async Task<IReadOnlyList<SavedPassengerDto>> GetPassengersAsync(Guid userId)
    {
        return await _db.SavedPassengers.AsNoTracking().Where(passenger => passenger.UserId == userId)
            .OrderBy(passenger => passenger.FullName)
            .Select(passenger => new SavedPassengerDto(passenger.Id, passenger.FullName,
                passenger.PassengerType.ToString(), passenger.NationalId, passenger.PassportNumber,
                passenger.Nationality, passenger.Relationship.ToString()))
            .ToListAsync();
    }

    public async Task<SavedPassengerDto> SavePassengerAsync(Guid userId, SavePassengerRequest request)
    {
        if (request == null || string.IsNullOrWhiteSpace(request.FullName) ||
            !Enum.TryParse<PassengerType>(request.PassengerType, true, out var type) ||
            !Enum.TryParse<Relationship>(request.Relationship, true, out var relationship) ||
            (type == PassengerType.Egyptian && string.IsNullOrWhiteSpace(request.NationalId)) ||
            (type == PassengerType.Foreigner && string.IsNullOrWhiteSpace(request.PassportNumber)))
            throw new TravelException(400, "ValidationError", "Passenger details are incomplete or invalid.");
        if (type == PassengerType.Egyptian && await _db.SavedPassengers.AnyAsync(passenger =>
            passenger.UserId == userId && passenger.NationalId == request.NationalId))
            throw new TravelException(409, "PassengerAlreadySaved", "A passenger with this national ID is already saved.");

        var passenger = new SavedPassenger
        {
            UserId = userId,
            FullName = request.FullName.Trim(),
            PassengerType = type,
            NationalId = request.NationalId,
            PassportNumber = request.PassportNumber,
            Nationality = request.Nationality,
            Relationship = relationship
        };
        _db.SavedPassengers.Add(passenger);
        await _db.SaveChangesAsync();
        return new SavedPassengerDto(passenger.Id, passenger.FullName, type.ToString(),
            passenger.NationalId, passenger.PassportNumber, passenger.Nationality, relationship.ToString());
    }

    public BookingTermsDto GetBookingTerms() => new(60, 30, 12.5m, BookingTermsVersion);

    public Task<BookingDto> CreateBookingAsync(
        Guid userId,
        string idempotencyKey,
        CreateBookingRequest request) =>
        CreateBookingCoreAsync(userId, idempotencyKey, request, false);

    public Task<BookingDto> CreateCounterBookingAsync(Guid staffUserId, CreateBookingRequest request) =>
        CreateBookingCoreAsync(staffUserId, null, request, true);

    private async Task<BookingDto> CreateBookingCoreAsync(
        Guid userId,
        string? idempotencyKey,
        CreateBookingRequest request,
        bool counterSale)
    {
        if (request == null || request.SeatHoldIds == null || request.Passengers == null)
            throw new TravelException(400, "ValidationError", "Booking details are required.");
        if (!counterSale && (string.IsNullOrWhiteSpace(idempotencyKey) || idempotencyKey.Length > 128))
            throw new TravelException(400, "InvalidIdempotencyKey", "A valid Idempotency-Key header is required.");
        if (!request.TermsAccepted)
            throw new TravelException(400, "TermsNotAccepted", "Booking terms must be accepted.");
        if (request.TermsVersion != BookingTermsVersion)
            throw new TravelException(400, "TermsVersionChanged", "Booking terms have changed. Please review and accept them again.");
        if (request.SeatHoldIds.Count == 0 || request.SeatHoldIds.Count > MaximumHeldSeats ||
            request.SeatHoldIds.Distinct().Count() != request.SeatHoldIds.Count ||
            request.SeatHoldIds.Count != request.Passengers.Count)
            throw new TravelException(400, "ValidationError", "Provide one passenger for each of the selected seats.");
        if (request.Passengers.Any(passenger => passenger == null))
            throw new TravelException(400, "ValidationError", "Passenger details are required.");
        var duplicatePassengerIndex = FindDuplicateIdentity(request.Passengers);
        if (duplicatePassengerIndex.HasValue)
            throw new TravelException(409, "DuplicatePassenger", "The booking contains a duplicate passenger identity.",
                new { field = duplicatePassengerIndex.Value });
        if (counterSale && request.Passengers.Any(passenger => passenger.SavedPassengerId.HasValue))
            throw new TravelException(400, "ValidationError", "Counter bookings require inline passenger details.");
        CashierShift? counterShift = null;
        if (counterSale)
        {
            counterShift = await _db.CashierShifts
                .SingleOrDefaultAsync(shift =>
                    shift.CashierUserId == userId &&
                    shift.ClosedAtUtc == null,
                    cancellationToken: default);
            if (counterShift == null)
                throw new TravelException(409, "NoOpenShift", "There is no open shift for this cashier.");
        }

        var requestHash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(JsonSerializer.Serialize(request))));
        await using var transaction = await _db.Database.BeginTransactionAsync(System.Data.IsolationLevel.Serializable);
        var previous = counterSale ? null : await _db.Bookings
            .Include(booking => booking.Tickets).ThenInclude(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .FirstOrDefaultAsync(booking => booking.BookerUserId == userId && booking.IdempotencyKey == idempotencyKey);
        if (previous != null)
        {
            if (previous.IdempotencyRequestHash != requestHash)
                throw new TravelException(409, "IdempotencyKeyInUse", "This Idempotency-Key was already used for a different request.");
            return ToBookingDto(previous);
        }

        var run = await GetRunAsync(request.TripRunId);
        var segment = GetSegment(run, request.FromStationId, request.ToStationId);
        if (segment == null)
            throw new TravelException(400, "InvalidRouteSegment", "The stations are not in travel order on this trip.");
        if (run.Status != TrainRunStatus.Scheduled || GetDepartureDateTime(run, segment.Value.From) <= DateTime.UtcNow)
            throw new TravelException(422, "TripNotBookable", "This trip is not available for booking.");

        var holds = await _db.SeatHolds.Include(hold => hold.Seat).ThenInclude(seat => seat.Carriage)
            .Where(hold => hold.TrainRunId == run.Id && hold.UserId == userId &&
                request.SeatHoldIds.Contains(hold.Id)).ToListAsync();
        var holdOrder = request.SeatHoldIds.Select((id, index) => new { id, index })
            .ToDictionary(item => item.id, item => item.index);
        holds = holds.OrderBy(hold => holdOrder[hold.Id]).ToList();
        if (holds.Count != request.SeatHoldIds.Count)
            throw new TravelException(422, "HoldExpired", "One or more seat holds expired or do not belong to you.");
        if (holds.Any(hold => hold.ExpiresAtUtc <= DateTime.UtcNow))
            throw new TravelException(422, "HoldExpired", "One or more seat holds expired.");
        if (holds.Any(hold => hold.FromRouteStopId != segment.Value.From.Id || hold.ToRouteStopId != segment.Value.To.Id))
            throw new TravelException(409, "SeatUnavailable", "Seat holds do not match the selected travel segment.");

        var inlineTickets = new List<Ticket>();
        for (var index = 0; index < request.Passengers.Count; index++)
        {
            var passenger = request.Passengers[index];
            SavedPassenger? saved = null;
            if (passenger.SavedPassengerId.HasValue)
            {
                saved = await _db.SavedPassengers.SingleOrDefaultAsync(item =>
                    item.Id == passenger.SavedPassengerId && item.UserId == userId);
                if (saved == null)
                    throw new TravelException(400, "ValidationError", $"Passenger at index {index} is invalid.", new { field = index });
            }

            var type = saved?.PassengerType ??
                (Enum.TryParse<PassengerType>(passenger.PassengerType, true, out var parsedType) ? parsedType :
                    throw new TravelException(400, "ValidationError", $"Passenger at index {index} has an invalid type.", new { field = index }));
            var fullName = saved?.FullName ?? passenger.FullName?.Trim();
            if (string.IsNullOrWhiteSpace(fullName) ||
                (type == PassengerType.Egyptian && string.IsNullOrWhiteSpace(saved?.NationalId ?? passenger.NationalId)) ||
                (type == PassengerType.Foreigner && string.IsNullOrWhiteSpace(saved?.PassportNumber ?? passenger.PassportNumber)))
                throw new TravelException(400, "ValidationError", $"Passenger at index {index} is incomplete.", new { field = index });

            var identity = type == PassengerType.Egyptian
                ? saved?.NationalId ?? passenger.NationalId
                : saved?.PassportNumber ?? passenger.PassportNumber;
            var fare = await _db.FareRules.Where(rule => rule.IsActive &&
                    rule.FromStationId == request.FromStationId && rule.ToStationId == request.ToStationId &&
                    rule.Class == holds[index].Seat.Carriage.Class && rule.Category == TicketCategory.Standard &&
                    rule.EffectiveFrom <= run.TravelDate)
                .OrderByDescending(rule => rule.EffectiveFrom).FirstOrDefaultAsync();
            if (fare == null)
                throw new TravelException(422, "FareNotConfigured", "No active fare is configured for the selected route and carriage.");

            inlineTickets.Add(new Ticket
            {
                TrainRunId = run.Id,
                SeatId = holds[index].SeatId,
                Seat = holds[index].Seat,
                FromRouteStopId = segment.Value.From.Id,
                ToRouteStopId = segment.Value.To.Id,
                SavedPassengerId = saved?.Id,
                PassengerFullName = fullName,
                PassengerType = type,
                PassengerNationalId = type == PassengerType.Egyptian ? identity : null,
                PassengerPassportNumber = type == PassengerType.Foreigner ? identity : null,
                PassengerNationality = saved?.Nationality ?? passenger.Nationality ?? "EG",
                Category = TicketCategory.Standard,
                Price = fare.Price,
                QrToken = Convert.ToHexString(RandomNumberGenerator.GetBytes(24))
            });
        }

        var duplicateTicketIndex = FindDuplicateIdentity(inlineTickets);
        if (duplicateTicketIndex.HasValue)
            throw new TravelException(409, "DuplicatePassenger", "The booking contains a duplicate passenger identity.",
                new { field = duplicateTicketIndex.Value });

        var booking = new BookingEntity
        {
            Reference = "ENR-" + Convert.ToHexString(RandomNumberGenerator.GetBytes(5)).ToUpperInvariant(),
            BookerUserId = counterSale ? null : userId,
            TrainRunId = run.Id,
            Channel = counterSale ? BookingChannel.Counter : BookingChannel.MobileApp,
            CreatedByStaffUserId = counterSale ? userId : null,
            IdempotencyKey = idempotencyKey,
            IdempotencyRequestHash = requestHash,
            TermsVersion = request.TermsVersion,
            TermsAcceptedAtUtc = DateTime.UtcNow,
            TotalAmount = inlineTickets.Sum(ticket => ticket.Price),
            Tickets = inlineTickets
        };
        _db.Bookings.Add(booking);
        _db.SeatHolds.RemoveRange(holds);
        if (counterSale && counterShift != null)
        {
            _db.CashierTransactions.Add(new CashierTransaction
            {
                ShiftId = counterShift.Id,
                CashierUserId = userId,
                Type = CashierTransactionType.Sale,
                Reference = booking.Reference,
                Amount = booking.TotalAmount,
                Status = "Waiting",
                BookingId = booking.Id,
                PassengerName = string.Join(", ", booking.Tickets.Select(ticket => ticket.PassengerFullName).Distinct())
            });
        }
        await _db.SaveChangesAsync();
        await transaction.CommitAsync();
        var savedBooking = await _db.Bookings.AsNoTracking()
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .SingleAsync(item => item.Id == booking.Id);
        return ToBookingDto(savedBooking);
    }

    public async Task<BookingDto> GetBookingAsync(Guid userId, string reference)
    {
        var booking = await _db.Bookings.AsNoTracking()
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .SingleOrDefaultAsync(item => item.Reference == reference);
        if (booking == null)
            throw new TravelException(404, "BookingNotFound", "Booking not found.");
        if (booking.BookerUserId != userId)
            throw new TravelException(403, "NotBookingOwner", "You cannot access another passenger's booking.");
        return ToBookingDto(booking);
    }

    public async Task<QuickBookDto?> GetQuickBookAsync(Guid userId)
    {
        var last = await _db.Tickets.AsNoTracking()
            .Where(ticket => ticket.Booking.BookerUserId == userId &&
                ticket.Booking.Status != BookingStatus.Cancelled &&
                ticket.Status != TicketStatus.Cancelled &&
                ticket.Status != TicketStatus.AutoCancelled)
            .OrderByDescending(ticket => ticket.CreatedAtUtc)
            .Select(ticket => new
            {
                FromStationId = ticket.FromStop.StationId,
                ToStationId = ticket.ToStop.StationId,
                ticket.TrainRun.TravelDate
            }).FirstOrDefaultAsync();
        return last == null ? null : new QuickBookDto(last.FromStationId, last.ToStationId, last.TravelDate);
    }

    public async Task<IReadOnlyList<FrequentTripDto>> GetFrequentTripsAsync(Guid userId, bool all)
    {
        var tickets = await _db.Tickets.AsNoTracking()
            .Where(ticket => ticket.Booking.BookerUserId == userId &&
                ticket.Booking.Status != BookingStatus.Cancelled &&
                ticket.Status != TicketStatus.Cancelled &&
                ticket.Status != TicketStatus.AutoCancelled)
            .Select(ticket => new
            {
                FromId = ticket.FromStop.StationId,
                ToId = ticket.ToStop.StationId,
                From = ticket.FromStop.Station.NameEn,
                To = ticket.ToStop.Station.NameEn,
                Departure = ticket.FromStop.DepartureTime,
                ticket.TrainRun.TravelDate
            })
            .ToListAsync();
        var frequent = tickets.GroupBy(ticket => new
            {
                ticket.FromId,
                ticket.ToId,
                ticket.From,
                ticket.To,
                ticket.Departure
            })
            .Select(group => new
            {
                item = new FrequentTripDto(
                    group.Key.From,
                    group.Key.To,
                    group.Key.Departure?.ToString("HH:mm"),
                    group.Select(ticket => ticket.TravelDate.DayOfWeek.ToString()).Distinct().ToList()),
                count = group.Count()
            })
            .OrderByDescending(item => item.count)
            .ThenBy(item => item.item.FromStation)
            .Select(item => item.item)
            .ToList();
        return all ? frequent : frequent.Take(3).ToList();
    }

    public async Task<IReadOnlyList<NextDepartureDto>> GetNextDeparturesAsync(Guid stationId, DateOnly? date = null)
    {
        if (!await _db.Stations.AnyAsync(station => station.Id == stationId && station.IsActive))
            throw new TravelException(404, "StationNotFound", "Station not found.");
        var fromDate = date ?? DateOnly.FromDateTime(DateTime.UtcNow);
        var runs = await GetSearchableRunsAsync(fromDate, fromDate.AddDays(1));
        var departures = runs.SelectMany(run => run.TrainSchedule.Route.Stops
                .Where(stop => stop.StationId == stationId && stop.DepartureTime.HasValue)
                .SelectMany(stop => run.TrainSchedule.Route.Stops.Where(destination => destination.Sequence > stop.Sequence)
                    .OrderBy(destination => destination.Sequence).Take(1)
                    .Select(destination => new NextDepartureDto(
                        run.TrainSchedule.Train.Number,
                        GetDepartureDateTime(run, stop),
                        destination.Station.NameEn))))
            .OrderBy(item => item.DepartureTime).ToList();
        return date.HasValue
            ? departures
            : departures.Where(item => item.DepartureTime > DateTime.UtcNow).ToList();
    }

    public async Task<ReturnSuggestionDto?> GetReturnSuggestionAsync(Guid userId, string reference)
    {
        var booking = await _db.Bookings.AsNoTracking()
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.FromStop)
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.ToStop)
            .SingleOrDefaultAsync(item => item.Reference == reference);
        if (booking == null)
            throw new TravelException(404, "BookingNotFound", "Booking not found.");
        if (booking.BookerUserId != userId)
            throw new TravelException(403, "NotBookingOwner", "You cannot access another passenger's booking.");
        var firstTicket = booking.Tickets.FirstOrDefault();
        if (firstTicket == null)
            return null;

        var originalRun = await GetRoutingRunAsync(booking.TrainRunId);
        var suggestions = await GetReturnSuggestionsAsync(
            [(booking.TrainRunId, originalRun, firstTicket)]);
        return suggestions[booking.TrainRunId];
    }

    public async Task<IReadOnlyDictionary<Guid, ReturnSuggestionDto?>> GetReturnSuggestionsAsync(
        IReadOnlyCollection<(Guid BookingId, TrainRun Run, Ticket Ticket)> bookings)
    {
        if (bookings.Count == 0)
            return new Dictionary<Guid, ReturnSuggestionDto?>();

        var windows = bookings.Select(item => new ReturnRunWindow(
                item.Run.TravelDate,
                item.Run.TravelDate.AddDays(31),
                item.Ticket.ToStop.StationId,
                item.Ticket.FromStop.StationId))
            .Distinct()
            .ToArray();
        var runs = await GetReturnCandidateRunsAsync(windows);
        var suggestions = new Dictionary<Guid, ReturnSuggestionDto?>(bookings.Count);

        foreach (var (bookingId, originalRun, ticket) in bookings)
        {
            var fromStationId = ticket.ToStop.StationId;
            var toStationId = ticket.FromStop.StationId;
            var originalArrival = GetArrivalDateTime(originalRun, GetStop(originalRun, ticket.ToRouteStopId)!);
            var endDate = originalRun.TravelDate.AddDays(31);
            var suggestion = runs.Where(run => run.TravelDate >= originalRun.TravelDate &&
                    run.TravelDate < endDate &&
                    GetSegment(run, fromStationId, toStationId) is not null)
                .Where(run =>
                {
                    var segment = GetSegment(run, fromStationId, toStationId)!.Value;
                    return GetDepartureDateTime(run, segment.From) > originalArrival;
                })
                .OrderBy(run =>
                {
                    var segment = GetSegment(run, fromStationId, toStationId)!.Value;
                    return GetDepartureDateTime(run, segment.From);
                })
                .FirstOrDefault();

            if (suggestion == null)
            {
                suggestions.Add(bookingId, new ReturnSuggestionDto(fromStationId, toStationId, null, null));
                continue;
            }

            var returnSegment = GetSegment(suggestion, fromStationId, toStationId)!.Value;
            suggestions.Add(bookingId, new ReturnSuggestionDto(
                fromStationId,
                toStationId,
                suggestion.Id,
                GetDepartureDateTime(suggestion, returnSegment.From)));
        }

        return suggestions;
    }

    private async Task<List<TrainRun>> GetReturnCandidateRunsAsync(ReturnRunWindow[] windows)
    {
        var stationIds = windows
            .SelectMany(window => new[] { window.FromStationId, window.ToStationId })
            .Distinct()
            .ToArray();
        var predicate = BuildReturnRunsFilter(windows);

        return await _db.TrainRuns.AsNoTracking()
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops.Where(stop => stationIds.Contains(stop.StationId)))
            .Where(predicate)
            .Where(run => run.TrainSchedule.IsActive &&
                run.TrainSchedule.Train.IsActive &&
                run.TrainSchedule.Route.IsActive)
            .ToListAsync();
    }

    private static Expression<Func<TrainRun, bool>> BuildReturnRunsFilter(ReturnRunWindow[] windows)
    {
        var run = Expression.Parameter(typeof(TrainRun), "run");
        var travelDate = Expression.Property(run, nameof(TrainRun.TravelDate));
        var routeStops = Expression.Property(
            Expression.Property(
                Expression.Property(run, nameof(TrainRun.TrainSchedule)),
                nameof(TrainSchedule.Route)),
            nameof(Route.Stops));
        Expression body = Expression.Constant(false);

        foreach (var window in windows)
        {
            var dateRange = Expression.AndAlso(
                Expression.GreaterThanOrEqual(travelDate, Expression.Constant(window.Start)),
                Expression.LessThan(travelDate, Expression.Constant(window.End)));
            var matchesFrom = HasStation(window.FromStationId);
            var matchesTo = HasStation(window.ToStationId);
            body = Expression.OrElse(
                body,
                Expression.AndAlso(dateRange, Expression.AndAlso(matchesFrom, matchesTo)));
        }

        return Expression.Lambda<Func<TrainRun, bool>>(body, run);

        Expression HasStation(Guid stationId)
        {
            var stop = Expression.Parameter(typeof(RouteStop), "stop");
            var predicate = Expression.Lambda(
                Expression.Equal(
                    Expression.Property(stop, nameof(RouteStop.StationId)),
                    Expression.Constant(stationId)),
                stop);
            return Expression.Call(
                typeof(Enumerable),
                nameof(Enumerable.Any),
                [typeof(RouteStop)],
                routeStops,
                predicate);
        }
    }

    public async Task<TrainRun> GetRunAsync(Guid runId)
    {
        var run = await _db.TrainRuns
            .AsSplitQuery()
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Train).ThenInclude(train => train.Carriages).ThenInclude(carriage => carriage.Seats)
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .Include(item => item.Stops)
            .SingleOrDefaultAsync(item => item.Id == runId);
        return run ?? throw new TravelException(404, "TripRunNotFound", "Trip run not found.");
    }

    public static DateTime GetDepartureDateTime(TrainRun run, RouteStop stop) =>
        GetDepartureDateTime(
            run.TravelDate,
            stop.DepartureTime,
            stop.ArrivalTime,
            stop.DepartureDayOffset,
            stop.ArrivalDayOffset);

    public static DateTime GetDepartureDateTime(
        DateOnly travelDate,
        TimeOnly? departureTime,
        TimeOnly? arrivalTime,
        int departureDayOffset,
        int arrivalDayOffset)
    {
        var time = departureTime ?? arrivalTime ?? TimeOnly.MinValue;
        var dayOffset = departureTime.HasValue ? departureDayOffset : arrivalDayOffset;
        return DateTime.SpecifyKind(travelDate.AddDays(dayOffset).ToDateTime(time), DateTimeKind.Utc);
    }

    public static DateTime GetArrivalDateTime(TrainRun run, RouteStop stop) =>
        GetStopDateTime(run, stop, true);

    private static DateTime GetStopDateTime(TrainRun run, RouteStop stop, bool arrival)
    {
        var time = arrival
            ? stop.ArrivalTime ?? stop.DepartureTime ?? TimeOnly.MinValue
            : stop.DepartureTime ?? stop.ArrivalTime ?? TimeOnly.MinValue;
        var dayOffset = arrival
            ? stop.ArrivalTime.HasValue ? stop.ArrivalDayOffset : stop.DepartureDayOffset
            : stop.DepartureTime.HasValue ? stop.DepartureDayOffset : stop.ArrivalDayOffset;
        return DateTime.SpecifyKind(run.TravelDate.AddDays(dayOffset).ToDateTime(time), DateTimeKind.Utc);
    }

    private async Task<List<TrainRun>> GetSearchableRunsAsync(DateOnly from, DateOnly until)
    {
        return await _db.TrainRuns.AsNoTracking()
            .AsSplitQuery()
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train).ThenInclude(train => train.Carriages).ThenInclude(carriage => carriage.Seats)
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops).ThenInclude(stop => stop.Station)
            .Where(run => run.TravelDate >= from && run.TravelDate < until &&
                run.TrainSchedule.IsActive && run.TrainSchedule.Train.IsActive && run.TrainSchedule.Route.IsActive)
            .ToListAsync();
    }

    private async Task<List<TrainRun>> GetRoutingRunsAsync(DateOnly from, DateOnly until)
    {
        return await _db.TrainRuns.AsNoTracking()
            .Include(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops)
            .Where(run => run.TravelDate >= from && run.TravelDate < until &&
                run.TrainSchedule.IsActive && run.TrainSchedule.Train.IsActive && run.TrainSchedule.Route.IsActive)
            .ToListAsync();
    }

    private async Task<TrainRun> GetRoutingRunAsync(Guid runId)
    {
        var run = await _db.TrainRuns.AsNoTracking()
            .Include(item => item.TrainSchedule).ThenInclude(schedule => schedule.Route).ThenInclude(route => route.Stops)
            .SingleOrDefaultAsync(item => item.Id == runId);
        return run ?? throw new TravelException(404, "TripRunNotFound", "Trip run not found.");
    }

    private async Task<HashSet<Guid>> FindStationsWithServiceAsync(Guid from, Guid to)
    {
        return await _db.RouteStops.AsNoTracking()
            .Where(stop => _db.TrainSchedules.Any(schedule =>
                schedule.RouteId == stop.RouteId &&
                schedule.IsActive &&
                schedule.Route.IsActive &&
                schedule.Route.Stops.Any(fromStop =>
                    fromStop.StationId == from &&
                    schedule.Route.Stops.Any(toStop =>
                        toStop.StationId == to &&
                        fromStop.Sequence < toStop.Sequence))))
            .Select(stop => stop.StationId)
            .Distinct()
            .ToHashSetAsync();
    }

    private async Task EnsureStationsAsync(Guid from, Guid to)
    {
        var count = await _db.Stations.CountAsync(station => station.IsActive && (station.Id == from || station.Id == to));
        if (count != 2)
            throw new TravelException(404, "StationNotFound", "Origin or destination station was not found.");
    }

    private async Task<Dictionary<(Guid RunId, CarriageClass Class), int>> GetAvailableSeatCountsAsync(
        IReadOnlyCollection<TrainRun> runs,
        IReadOnlyDictionary<Guid, (RouteStop From, RouteStop To)> segments)
    {
        var counts = new Dictionary<(Guid RunId, CarriageClass Class), int>();
        if (segments.Count == 0)
            return counts;

        var runIds = segments.Keys.ToArray();
        var tickets = await _db.Tickets.AsNoTracking()
            .Where(ticket => runIds.Contains(ticket.TrainRunId) &&
                (ticket.Status == TicketStatus.PendingActivation || ticket.Status == TicketStatus.Activated))
            .Select(ticket => new
            {
                ticket.TrainRunId,
                ticket.SeatId,
                FromSequence = ticket.FromStop.Sequence,
                ToSequence = ticket.ToStop.Sequence
            })
            .ToListAsync();
        var now = DateTime.UtcNow;
        var holds = await _db.SeatHolds.AsNoTracking()
            .Where(hold => runIds.Contains(hold.TrainRunId) && hold.ExpiresAtUtc > now)
            .Select(hold => new
            {
                hold.TrainRunId,
                hold.SeatId,
                hold.FromRouteStopId,
                hold.ToRouteStopId
            })
            .ToListAsync();
        var runsById = runs.ToDictionary(run => run.Id);
        var unavailableSeats = new Dictionary<Guid, HashSet<Guid>>();

        HashSet<Guid> GetUnavailableSeats(Guid runId)
        {
            if (!unavailableSeats.TryGetValue(runId, out var seatIds))
            {
                seatIds = [];
                unavailableSeats.Add(runId, seatIds);
            }
            return seatIds;
        }

        foreach (var ticket in tickets)
        {
            var segment = segments[ticket.TrainRunId];
            if (Overlaps(ticket.FromSequence, ticket.ToSequence, segment.From.Sequence, segment.To.Sequence))
                GetUnavailableSeats(ticket.TrainRunId).Add(ticket.SeatId);
        }

        var stopSequences = runsById.ToDictionary(
            item => item.Key,
            item => item.Value.TrainSchedule.Route.Stops.ToDictionary(stop => stop.Id, stop => stop.Sequence));
        foreach (var hold in holds)
        {
            var segment = segments[hold.TrainRunId];
            var routeStops = stopSequences[hold.TrainRunId];
            var overlaps = !hold.FromRouteStopId.HasValue || !hold.ToRouteStopId.HasValue ||
                !routeStops.TryGetValue(hold.FromRouteStopId.Value, out var fromSequence) ||
                !routeStops.TryGetValue(hold.ToRouteStopId.Value, out var toSequence) ||
                Overlaps(fromSequence, toSequence, segment.From.Sequence, segment.To.Sequence);
            if (overlaps)
                GetUnavailableSeats(hold.TrainRunId).Add(hold.SeatId);
        }

        foreach (var run in runs)
        {
            var occupied = unavailableSeats.TryGetValue(run.Id, out var seatIds) ? seatIds : [];
            foreach (var carriageGroup in run.TrainSchedule.Train.Carriages.GroupBy(carriage => carriage.Class))
            {
                var availableCount = carriageGroup.Sum(carriage =>
                    carriage.Seats.Count(seat => !occupied.Contains(seat.Id)));
                counts.Add((run.Id, carriageGroup.Key), availableCount);
            }
        }
        return counts;
    }

    private async Task<List<FareRule>> GetFareRulesAsync(Guid from, Guid to, DateOnly until)
    {
        return await _db.FareRules.AsNoTracking().Where(rule => rule.IsActive &&
            rule.FromStationId == from && rule.ToStationId == to &&
            rule.Category == TicketCategory.Standard && rule.EffectiveFrom < until)
            .ToListAsync();
    }

    private static Dictionary<CarriageClass, decimal> GetPrices(IEnumerable<FareRule> fareRules, DateOnly travelDate)
    {
        return fareRules.Where(rule => rule.EffectiveFrom <= travelDate)
            .GroupBy(rule => rule.Class)
            .ToDictionary(group => group.Key, group => group.OrderByDescending(rule => rule.EffectiveFrom).First().Price);
    }

    private static (RouteStop From, RouteStop To)? GetSegment(TrainRun run, Guid from, Guid to) =>
        GetSegment(run.TrainSchedule.Route.Stops, from, to);

    private static (RouteStop From, RouteStop To)? GetSegment(IEnumerable<RouteStop> stops, Guid from, Guid to)
    {
        var ordered = stops.OrderBy(stop => stop.Sequence).ToList();
        var fromStop = ordered.FirstOrDefault(stop => stop.StationId == from);
        var toStop = ordered.FirstOrDefault(stop => stop.StationId == to);
        return fromStop == null || toStop == null || fromStop.Sequence >= toStop.Sequence
            ? null
            : (fromStop, toStop);
    }

    private static RouteStop? GetStop(TrainRun run, Guid routeStopId) =>
        run.TrainSchedule.Route.Stops.FirstOrDefault(stop => stop.Id == routeStopId);

    private static bool Overlaps(int aFrom, int aTo, int bFrom, int bTo) => aFrom < bTo && bFrom < aTo;

    private static bool HoldOverlaps(TrainRun run, SeatHold hold, int fromSequence, int toSequence)
    {
        if (!hold.FromRouteStopId.HasValue || !hold.ToRouteStopId.HasValue)
            return true;
        var from = GetStop(run, hold.FromRouteStopId.Value);
        var to = GetStop(run, hold.ToRouteStopId.Value);
        return from == null || to == null || Overlaps(from.Sequence, to.Sequence, fromSequence, toSequence);
    }

    private static int? FindDuplicateIdentity(IReadOnlyList<InlinePassengerRequest> passengers)
    {
        var identities = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        for (var index = 0; index < passengers.Count; index++)
        {
            var passenger = passengers[index];
            var identity = string.Equals(passenger.PassengerType, "Egyptian", StringComparison.OrdinalIgnoreCase)
                ? passenger.NationalId
                : passenger.PassportNumber;
            if (!string.IsNullOrWhiteSpace(identity) && !identities.Add(identity))
                return index;
        }
        return null;
    }

    private static int? FindDuplicateIdentity(IReadOnlyList<Ticket> tickets)
    {
        var identities = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        for (var index = 0; index < tickets.Count; index++)
        {
            var ticket = tickets[index];
            var identity = ticket.PassengerType == PassengerType.Egyptian
                ? ticket.PassengerNationalId
                : ticket.PassengerPassportNumber;
            if (!string.IsNullOrWhiteSpace(identity) && !identities.Add(identity))
                return index;
        }
        return null;
    }

    private static BookingDto ToBookingDto(BookingEntity booking) => new(
        booking.Reference,
        booking.Status.ToString(),
        booking.TotalAmount,
        booking.Tickets.Select(ticket => new TicketDto(
            ticket.Id,
            ticket.SeatId,
            ticket.PassengerFullName,
            ticket.Seat.Carriage.Number,
            ticket.Seat.Number,
            ticket.Status.ToString(),
            ticket.QrToken)).ToList(),
        booking.Channel.ToString());
}

public sealed class TravelException : Exception
{
    public TravelException(int statusCode, string code, string message, object? data = null) : base(message)
    {
        StatusCode = statusCode;
        Code = code;
        DataPayload = data;
    }

    public int StatusCode { get; }
    public string Code { get; }
    public object? DataPayload { get; }
}
