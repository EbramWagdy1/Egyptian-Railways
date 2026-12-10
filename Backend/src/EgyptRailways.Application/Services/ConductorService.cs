using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Routes;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace EgyptRailways.Application.Services;

public sealed class ConductorService
{
    private static readonly TimeZoneInfo CairoTimeZone = TimeZoneInfo.FindSystemTimeZoneById("Egypt Standard Time");

    private readonly AppDbContext _db;

    public ConductorService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<ConductorDashboardDto> GetCurrentTripAsync(
        Guid staffUserId,
        CancellationToken cancellationToken = default)
    {
        var scope = await GetCurrentRunScopeAsync(staffUserId, cancellationToken);
        var manifest = await GetManifestAsync(scope.TrainRunId, scope.CarriageIds, cancellationToken);
        var ticketIds = manifest.Select(ticket => ticket.Id).ToList();
        var checkedIds = ticketIds.Count == 0
            ? new HashSet<Guid>()
            : (await _db.TicketScanLogs.AsNoTracking()
                .Where(log => ticketIds.Contains(log.TicketId ?? Guid.Empty) &&
                    log.Purpose == ScanPurpose.BoardingCheck &&
                    log.Result == ScanResult.Success)
                .Select(log => log.TicketId!.Value)
                .Distinct()
                .ToListAsync(cancellationToken))
                .ToHashSet();

        var inactive = manifest.Count(ticket => ticket.Status != TicketStatus.Activated);
        var checkedCount = manifest.Count(ticket =>
            ticket.Status == TicketStatus.Activated && checkedIds.Contains(ticket.Id));
        var notChecked = manifest.Count - inactive - checkedCount;

        var run = scope.Sample.TrainRun;
        var route = run.TrainSchedule.Route;
        var origin = route.Stops.OrderBy(stop => stop.Sequence).First();

        return new ConductorDashboardDto(
            scope.TrainRunId,
            run.TrainSchedule.Train.Number,
            route.NameEn,
            scope.CarriageNumbers,
            CashierService.ToOffset(TravelService.GetDepartureDateTime(run, origin)),
            checkedCount,
            manifest.Count,
            notChecked,
            inactive);
    }

    public async Task<ConductorScanDto> ScanAsync(
        Guid staffUserId,
        ConductorScanRequest request,
        CancellationToken cancellationToken = default)
    {
        var scope = await GetRunScopeAsync(staffUserId, request.TripRunId, cancellationToken);
        var source = CashierService.ParseScanSource(request.Source);
        var ticketQuery = TicketDetailsQuery();
        Ticket? ticket;

        if (request.TicketId is Guid ticketId)
        {
            if (source != ScanSource.ManualEntry || !string.IsNullOrWhiteSpace(request.Code))
                throw new TravelException(400, "InvalidScanRequest", "Manual ticket selection requires TicketId and ManualEntry source only.");
            ticket = await ticketQuery.SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
        }
        else if (source == ScanSource.ManualEntry)
        {
            if (string.IsNullOrWhiteSpace(request.Code))
                throw new TravelException(400, "InvalidScanRequest", "Enter a booking reference or select a ticket.");
            var matches = await ticketQuery
                .Where(item => item.TrainRunId == request.TripRunId &&
                    item.Booking.Reference == request.Code.Trim())
                .ToListAsync(cancellationToken);
            if (matches.Count == 0)
                throw new TravelException(404, "BookingNotFound", "No ticket was found for this booking on the assigned trip.");
            if (matches.Count > 1)
            {
                throw new TravelException(409, "MultipleTicketsFound",
                    "Select the passenger's ticket from the booking results.",
                    matches.Select(item => new { item.Id, item.PassengerFullName, item.Seat.Number }).ToList());
            }

            ticket = matches[0];
        }
        else
        {
            if (string.IsNullOrWhiteSpace(request.Code))
                throw new TravelException(400, "InvalidScanRequest", "A QR code is required.");
            ticket = await ticketQuery.SingleOrDefaultAsync(
                item => item.QrToken == request.Code.Trim(),
                cancellationToken);
        }

        if (ticket == null)
        {
            await AddScanLogAsync(null, request.Code, request.TripRunId, staffUserId,
                ScanResult.InvalidCode, source, cancellationToken);
            throw new TravelException(404, "InvalidCode", "The scanned code does not match a ticket.");
        }

        var rawCode = request.Code ?? ticket.QrToken;
        if (ticket.TrainRunId != request.TripRunId)
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.NotForThisTrain, source, cancellationToken);
            throw new TravelException(422, "NotForThisTrain", "This ticket is for another train.");
        }
        if (!scope.CarriageIds.Contains(ticket.Seat.CarriageId))
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.WrongCarriage, source, cancellationToken);
            throw new TravelException(422, "WrongCarriage", "This ticket is for another carriage.");
        }

        var cairoToday = DateOnly.FromDateTime(
            TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, CairoTimeZone));
        if (ticket.TrainRun.TravelDate != cairoToday)
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.Expired, source, cancellationToken);
            throw new TravelException(422, "WrongTravelDate", "This ticket is not valid for today's travel date.");
        }
        if (ticket.TrainRun.Status is TrainRunStatus.Cancelled or TrainRunStatus.Completed)
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.Cancelled, source, cancellationToken);
            throw new TravelException(422, "TripRunUnavailable", "This train run is cancelled or completed.");
        }
        if (ticket.Booking.Status == BookingStatus.Cancelled ||
            ticket.Status is TicketStatus.Cancelled or TicketStatus.AutoCancelled)
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.Cancelled, source, cancellationToken);
            throw new TravelException(422, "TicketCancelled", "This ticket is cancelled and cannot be used.");
        }
        if (ticket.Status != TicketStatus.Activated)
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.NotActivated, source, cancellationToken);
            throw new TravelException(422, "NotActivated",
                "The passenger must activate this ticket at a cashier window.",
                new { checks = new { bookingExists = true, trainMatches = true, dateIsToday = true, activated = false } });
        }

        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        var alreadyCheckedAt = await _db.TicketScanLogs.AsNoTracking()
            .Where(log => log.TicketId == ticket.Id &&
                log.Purpose == ScanPurpose.BoardingCheck &&
                log.Result == ScanResult.Success)
            .OrderBy(log => log.CreatedAtUtc)
            .Select(log => (DateTime?)log.CreatedAtUtc)
            .FirstOrDefaultAsync(cancellationToken);

        var fineAmount = ticket.Fines
            .Where(fine => !fine.IsSettled)
            .Sum(fine => fine.Amount);
        var warnings = fineAmount > 0 ? new[] { "FineDue" } : Array.Empty<string>();

        if (alreadyCheckedAt is DateTime previousCheck)
        {
            await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
                ScanResult.AlreadyChecked, source, cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            return new ConductorScanDto(
                "AlreadyChecked",
                ToConductorTicket(ticket),
                CashierService.ToOffset(previousCheck),
                AlreadyChecked: true,
                warnings,
                fineAmount);
        }

        var checkedAt = DateTime.UtcNow;
        ticket.UsedAtUtc = checkedAt;
        await AddScanLogAsync(ticket.Id, rawCode, request.TripRunId, staffUserId,
            ScanResult.Success, source, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new ConductorScanDto(
            "Valid",
            ToConductorTicket(ticket),
            CashierService.ToOffset(checkedAt),
            AlreadyChecked: false,
            warnings,
            fineAmount);
    }

    public async Task<IReadOnlyList<ConductorPassengerDto>> GetPassengersAsync(
        Guid staffUserId,
        Guid tripRunId,
        int carriageNumber,
        string status,
        CancellationToken cancellationToken = default)
    {
        var scope = await GetRunScopeAsync(staffUserId, tripRunId, cancellationToken);
        var carriageIndex = scope.CarriageNumbers.IndexOf(carriageNumber);
        if (carriageIndex < 0)
            throw new TravelException(403, "CarriageNotAssigned", "This carriage is not assigned to the conductor.");

        var tickets = await GetManifestQuery(tripRunId, new List<Guid> { scope.CarriageIds[carriageIndex] })
            .OrderBy(ticket => ticket.Seat.Number)
            .ToListAsync(cancellationToken);
        var ticketIds = tickets.Select(ticket => ticket.Id).ToList();
        var checkedAtByTicket = ticketIds.Count == 0
            ? new Dictionary<Guid, DateTime>()
            : await _db.TicketScanLogs.AsNoTracking()
                .Where(log => ticketIds.Contains(log.TicketId ?? Guid.Empty) &&
                    log.Purpose == ScanPurpose.BoardingCheck &&
                    log.Result == ScanResult.Success)
                .GroupBy(log => log.TicketId!.Value)
                .Select(group => new { TicketId = group.Key, CheckedAt = group.Min(log => log.CreatedAtUtc) })
                .ToDictionaryAsync(item => item.TicketId, item => item.CheckedAt, cancellationToken);

        var result = tickets.Select(ticket =>
        {
            var checkedAt = checkedAtByTicket.TryGetValue(ticket.Id, out var value) ? value : (DateTime?)null;
            var itemStatus = ticket.Status != TicketStatus.Activated
                ? "Inactive"
                : checkedAt.HasValue ? "Checked" : "NotChecked";
            return new ConductorPassengerDto(
                ticket.Id,
                ticket.Booking.Reference,
                ticket.Seat.Number,
                ticket.PassengerFullName,
                itemStatus,
                checkedAt.HasValue ? CashierService.ToOffset(checkedAt.Value) : null);
        });

        if (status.Equals("all", StringComparison.OrdinalIgnoreCase))
            return result.ToList();
        if (status.Equals("checked", StringComparison.OrdinalIgnoreCase))
            return result.Where(item => item.Status == "Checked").ToList();
        if (status.Equals("notChecked", StringComparison.OrdinalIgnoreCase))
            return result.Where(item => item.Status == "NotChecked").ToList();
        if (status.Equals("inactive", StringComparison.OrdinalIgnoreCase))
            return result.Where(item => item.Status == "Inactive").ToList();

        throw new TravelException(400, "InvalidStatus", "Status must be all, checked, notChecked, or inactive.");
    }

    public async Task<IReadOnlyList<ConductorTicketSummaryDto>> FindBookingAsync(
        Guid staffUserId,
        Guid tripRunId,
        string reference,
        CancellationToken cancellationToken = default)
    {
        var scope = await GetRunScopeAsync(staffUserId, tripRunId, cancellationToken);
        var normalizedReference = reference.Trim();
        if (normalizedReference.Length == 0 || normalizedReference.Length > 30)
            throw new TravelException(400, "InvalidReference", "Enter a valid booking reference.");

        var carriageIds = scope.CarriageIds;
        var tickets = await TicketDetailsQuery().AsNoTracking()
            .Where(ticket => ticket.TrainRunId == tripRunId &&
                carriageIds.Contains(ticket.Seat.CarriageId) &&
                ticket.Booking.Reference == normalizedReference)
            .OrderBy(ticket => ticket.Seat.Number)
            .ToListAsync(cancellationToken);
        if (tickets.Count == 0)
            throw new TravelException(404, "BookingNotFound", "No ticket was found for this booking in the assigned carriages.");

        var results = new List<ConductorTicketSummaryDto>(tickets.Count);
        foreach (var ticket in tickets)
            results.Add(ToConductorTicket(ticket));
        return results;
    }

    public async Task<ConductorTicketDto> GetTicketAsync(
        Guid staffUserId,
        Guid ticketId,
        CancellationToken cancellationToken = default)
    {
        var ticket = await TicketDetailsQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
        if (ticket == null)
            throw new TravelException(404, "TicketNotFound", "Ticket not found.");

        var scope = await GetRunScopeAsync(staffUserId, ticket.TrainRunId, cancellationToken);
        if (!scope.CarriageIds.Contains(ticket.Seat.CarriageId))
            throw new TravelException(403, "CarriageNotAssigned", "This ticket is outside the conductor's assigned carriages.");

        var checkedAt = await GetFirstCheckTimeAsync(ticket.Id, cancellationToken);
        var outstandingFineAmount = ticket.Fines
            .Where(fine => !fine.IsSettled)
            .Sum(fine => fine.Amount);
        return new ConductorTicketDto(
            ToConductorTicket(ticket),
            checkedAt.HasValue,
            checkedAt.HasValue ? CashierService.ToOffset(checkedAt.Value) : null,
            outstandingFineAmount);
    }

    public async Task<ConductorNoteDto> CreateNoteAsync(
        Guid staffUserId,
        CreateConductorNoteRequest request,
        CancellationToken cancellationToken = default)
    {
        var scope = await GetRunScopeAsync(staffUserId, request.TrainRunId, cancellationToken);
        var text = request.Text.Trim();
        if (text.Length == 0)
            throw new TravelException(400, "EmptyNote", "Note text is required.");

        if (request.TicketId is Guid ticketId)
        {
            var ticket = await _db.Tickets.AsNoTracking()
                .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
            if (ticket == null)
                throw new TravelException(404, "TicketNotFound", "Ticket not found.");

            var carriageIds = scope.CarriageIds;
            if (ticket.TrainRunId != scope.TrainRunId ||
                ticket.SeatId == Guid.Empty ||
                !await _db.Seats.AnyAsync(
                    seat => seat.Id == ticket.SeatId && carriageIds.Contains(seat.CarriageId),
                    cancellationToken))
            {
                throw new TravelException(403, "TicketOutsideAssignment", "The ticket is outside the conductor's assigned carriages.");
            }
        }

        var note = new ConductorIncidentNote
        {
            StaffUserId = staffUserId,
            TrainRunId = scope.TrainRunId,
            TicketId = request.TicketId,
            Text = text
        };
        await _db.ConductorIncidentNotes.AddAsync(note, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        return new ConductorNoteDto(
            note.Id,
            note.TrainRunId,
            note.TicketId,
            note.Text,
            CashierService.ToOffset(note.CreatedAtUtc));
    }

    public async Task<ConductorNoteDto> GetNoteAsync(
        Guid staffUserId,
        Guid noteId,
        CancellationToken cancellationToken = default)
    {
        var note = await _db.ConductorIncidentNotes.AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == noteId, cancellationToken);
        if (note == null)
            throw new TravelException(404, "ConductorNoteNotFound", "Conductor note not found.");

        var scope = await GetRunScopeAsync(staffUserId, note.TrainRunId, cancellationToken);
        if (note.TicketId is Guid ticketId)
        {
            var carriageIds = scope.CarriageIds;
            if (!await _db.Tickets.AsNoTracking().AnyAsync(
                    ticket => ticket.Id == ticketId &&
                        ticket.TrainRunId == scope.TrainRunId &&
                        carriageIds.Contains(ticket.Seat.CarriageId),
                    cancellationToken))
            {
                throw new TravelException(403, "TicketOutsideAssignment", "The note's ticket is outside the conductor's assigned carriages.");
            }
        }

        return new ConductorNoteDto(
            note.Id,
            note.TrainRunId,
            note.TicketId,
            note.Text,
            CashierService.ToOffset(note.CreatedAtUtc));
    }

    // ---------- helpers ----------

    // نطاق الكمسري في رحلة واحدة: كل العربيات اللي متعينة عليه في القطر
    private sealed record ConductorRunScope(
        Guid TrainRunId,
        ConductorAssignment Sample,
        List<Guid> CarriageIds,
        List<int> CarriageNumbers);

    private static ConductorRunScope ToScope(IReadOnlyList<ConductorAssignment> rows)
    {
        var ordered = rows.OrderBy(row => row.Carriage.Number).ToList();
        return new ConductorRunScope(
            ordered[0].TrainRunId,
            ordered[0],
            ordered.Select(row => row.CarriageId).ToList(),
            ordered.Select(row => row.Carriage.Number).ToList());
    }

    private async Task<ConductorRunScope> GetRunScopeAsync(
        Guid staffUserId,
        Guid tripRunId,
        CancellationToken cancellationToken)
    {
        await EnsureActiveConductorAsync(staffUserId, cancellationToken);
        var rows = await AssignmentDetailsQuery()
            .Where(item => item.StaffUserId == staffUserId && item.TrainRunId == tripRunId)
            .ToListAsync(cancellationToken);
        if (rows.Count == 0)
            throw new TravelException(403, "TripRunNotAssigned", "The trip run is not assigned to this conductor.");
        return ToScope(rows);
    }

    private async Task<ConductorRunScope> GetCurrentRunScopeAsync(
        Guid staffUserId,
        CancellationToken cancellationToken)
    {
        await EnsureActiveConductorAsync(staffUserId, cancellationToken);
        var cairoToday = DateOnly.FromDateTime(
            TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, CairoTimeZone));
        var rows = await AssignmentDetailsQuery()
            .Where(item => item.StaffUserId == staffUserId &&
                item.TrainRun.TravelDate == cairoToday &&
                (item.TrainRun.Status == TrainRunStatus.Scheduled ||
                 item.TrainRun.Status == TrainRunStatus.InProgress))
            .ToListAsync(cancellationToken);

        // تجميع الصفوف حسب الرحلة، ونختار الرحلة الحالية
        var current = rows
            .GroupBy(item => item.TrainRunId)
            .Select(group => group.ToList())
            .OrderByDescending(group => group[0].TrainRun.Status == TrainRunStatus.InProgress)
            .ThenBy(group => group[0].TrainRun.TrainSchedule.Route.Stops
                .OrderBy(stop => stop.Sequence)
                .Select(stop => TravelService.GetDepartureDateTime(group[0].TrainRun, stop))
                .FirstOrDefault())
            .FirstOrDefault();

        if (current == null)
            throw new TravelException(404, "NoActiveTrip", "No assigned train run is available for this conductor today.");
        return ToScope(current);
    }

    private async Task EnsureActiveConductorAsync(Guid staffUserId, CancellationToken cancellationToken)
    {
        var staff = await _db.StaffMembers.AsNoTracking()
            .Include(item => item.User)
            .SingleOrDefaultAsync(item => item.UserId == staffUserId, cancellationToken);
        if (staff == null || staff.Role != StaffRole.Conductor || !staff.IsActive || !staff.User.IsActive)
            throw new TravelException(403, "NotConductor", "An active conductor profile is required.");
    }

    private IQueryable<ConductorAssignment> AssignmentDetailsQuery() =>
        _db.ConductorAssignments.AsNoTracking()
            .Include(item => item.Carriage)
            .Include(item => item.TrainRun)
                .ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(item => item.TrainRun)
                .ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops);

    private IQueryable<Ticket> GetManifestQuery(Guid tripRunId, List<Guid> carriageIds) =>
        _db.Tickets.AsNoTracking()
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.Seat)
            .Where(ticket =>
                ticket.TrainRunId == tripRunId &&
                carriageIds.Contains(ticket.Seat.CarriageId) &&
                ticket.Booking.Status == BookingStatus.Confirmed);

    private async Task<List<Ticket>> GetManifestAsync(
        Guid tripRunId,
        List<Guid> carriageIds,
        CancellationToken cancellationToken) =>
        await GetManifestQuery(tripRunId, carriageIds).ToListAsync(cancellationToken);

    private IQueryable<Ticket> TicketDetailsQuery() =>
        _db.Tickets
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.Fines)
            .Include(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(ticket => ticket.FromStop).ThenInclude(stop => stop.Station)
            .Include(ticket => ticket.ToStop).ThenInclude(stop => stop.Station);

    private static ConductorTicketSummaryDto ToConductorTicket(Ticket ticket) =>
        new(
            ticket.Id,
            ticket.Booking.Reference,
            ticket.Status.ToString(),
            ticket.PassengerFullName,
            ticket.TrainRun.TrainSchedule.Train.Number,
            ticket.TrainRun.TravelDate,
            ticket.FromStop.Station.NameEn,
            ticket.ToStop.Station.NameEn,
            CashierService.ToOffset(TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop)),
            ticket.Seat.Carriage.Number,
            ticket.Seat.Number);

    private async Task<DateTime?> GetFirstCheckTimeAsync(
        Guid ticketId,
        CancellationToken cancellationToken) =>
        await _db.TicketScanLogs.AsNoTracking()
            .Where(log => log.TicketId == ticketId &&
                log.Purpose == ScanPurpose.BoardingCheck &&
                log.Result == ScanResult.Success)
            .OrderBy(log => log.CreatedAtUtc)
            .Select(log => (DateTime?)log.CreatedAtUtc)
            .FirstOrDefaultAsync(cancellationToken);

    private async Task AddScanLogAsync(
        Guid? ticketId,
        string? rawCode,
        Guid? trainRunId,
        Guid staffUserId,
        ScanResult result,
        ScanSource source,
        CancellationToken cancellationToken)
    {
        await _db.TicketScanLogs.AddAsync(new TicketScanLog
        {
            TicketId = ticketId,
            RawCode = rawCode?.Length > 200 ? rawCode[..200] : rawCode,
            TrainRunId = trainRunId,
            StaffUserId = staffUserId,
            Purpose = ScanPurpose.BoardingCheck,
            Result = result,
            Source = source
        }, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
    }
}