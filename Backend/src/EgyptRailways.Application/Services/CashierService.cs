using EgyptRailways.Application.DTOs.StaffDTOs;
using EgyptRailways.Domain.Entities.Booking;
using EgyptRailways.Domain.Entities.Users;
using EgyptRailways.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using System.Security.Cryptography;
using System.Text;

namespace EgyptRailways.Application.Services;

public sealed class CashierService
{
    private static readonly TimeZoneInfo CairoTimeZone = TimeZoneInfo.FindSystemTimeZoneById("Egypt Standard Time");

    private readonly AppDbContext _db;

    public CashierService(AppDbContext db)
    {
        _db = db;
    }

    public async Task<CashierDashboardDto> GetDashboardAsync(
        Guid staffUserId,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        var (dayStartUtc, nextDayStartUtc) = GetCairoDayBounds();
        var today = DateOnly.FromDateTime(
            TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, CairoTimeZone));

        var activatedToday = await _db.TicketScanLogs.CountAsync(log =>
            log.Purpose == ScanPurpose.Activation &&
            log.Result == ScanResult.Success &&
            log.StationId == staff.HomeStationId &&
            log.CreatedAtUtc >= dayStartUtc &&
            log.CreatedAtUtc < nextDayStartUtc,
            cancellationToken);

        var waitingForActivation = await _db.Tickets.CountAsync(ticket =>
            ticket.Status == TicketStatus.PendingActivation &&
            ticket.TrainRun.TravelDate == today &&
            ticket.FromStop.StationId == staff.HomeStationId,
            cancellationToken);
        var openShift = await _db.CashierShifts.AsNoTracking()
            .SingleOrDefaultAsync(shift =>
                shift.CashierUserId == staffUserId &&
                shift.ClosedAtUtc == null,
                cancellationToken);

        var recentLogs = await _db.TicketScanLogs.AsNoTracking()
            .Where(log =>
                log.Purpose == ScanPurpose.Activation &&
                log.Result == ScanResult.Success &&
                log.StationId == staff.HomeStationId)
            .OrderByDescending(log => log.CreatedAtUtc)
            .Take(10)
            .Include(log => log.Ticket).ThenInclude(ticket => ticket!.Seat).ThenInclude(seat => seat.Carriage)
            .Include(log => log.Ticket).ThenInclude(ticket => ticket!.TrainRun)
                .ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .ToListAsync(cancellationToken);

        var windowIds = recentLogs
            .Where(log => log.Ticket?.ActivationWindowId != null)
            .Select(log => log.Ticket!.ActivationWindowId!.Value)
            .Distinct()
            .ToList();
        var windows = await _db.TicketWindows.AsNoTracking()
            .Where(window => windowIds.Contains(window.Id))
            .ToDictionaryAsync(window => window.Id, window => window.Number, cancellationToken);

        var recentActivity = recentLogs
            .Where(log => log.Ticket != null)
            .Select(log =>
            {
                var ticket = log.Ticket!;
                return new CashierRecentActivityDto(
                    ticket.PassengerFullName,
                    ticket.TrainRun.TrainSchedule.Train.Number,
                    ticket.Seat.Carriage.Number,
                    ticket.Seat.Number,
                    ToOffset(ticket.ActivatedAtUtc ?? log.CreatedAtUtc),
                    ticket.ActivationWindowId is Guid windowId && windows.TryGetValue(windowId, out var number)
                        ? number
                        : null);
            })
            .ToList();

        return new CashierDashboardDto(
            staff.HomeStation.NameEn,
            $"Window {staff.TicketWindow!.Number}",
            activatedToday,
            waitingForActivation,
            recentActivity,
            openShift == null ? null : ToOffset(openShift.OpenedAtUtc),
            openShift == null ? null : ToOffset(openShift.OpenedAtUtc.AddHours(8)),
            openShift == null ? null : "Open shift");
    }

    public async Task<IReadOnlyList<CashierTicketDto>> FindBookingsAsync(
        Guid staffUserId,
        string reference,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        await GetOpenShiftAsync(staff, cancellationToken);
        var normalizedReference = reference.Trim();
        if (normalizedReference.Length == 0 || normalizedReference.Length > 30)
            throw new TravelException(400, "InvalidReference", "Enter a valid booking reference.");

        var tickets = await TicketDetailsQuery().AsNoTracking()
            .Where(ticket => ticket.Booking.Reference == normalizedReference)
            .OrderBy(ticket => ticket.Seat.Carriage.Number)
            .ThenBy(ticket => ticket.Seat.Number)
            .ToListAsync(cancellationToken);
        if (tickets.Count == 0)
            throw new TravelException(404, "BookingNotFound", "No booking was found with that reference.");

        return await ToCashierTicketsAsync(tickets, cancellationToken);
    }

    public async Task<CashierTicketDto> GetTicketAsync(
        Guid staffUserId,
        Guid ticketId,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        await GetOpenShiftAsync(staff, cancellationToken);
        var ticket = await TicketDetailsQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
        if (ticket == null)
            throw new TravelException(404, "TicketNotFound", "Ticket not found.");
        return await ToCashierTicketAsync(ticket, cancellationToken);
    }

    public async Task<CashierScanDto> ScanAsync(
        Guid staffUserId,
        StaffTicketScanRequest request,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        await GetOpenShiftAsync(staff, cancellationToken);
        var source = ParseScanSource(request.Source);
        if (source != ScanSource.QrCamera)
            throw new TravelException(400, "ManualLookupRequired", "Use the booking lookup endpoint for manual entry.");
        var code = request.Code.Trim();
        var ticket = await TicketDetailsQuery().AsNoTracking()
            .SingleOrDefaultAsync(item => item.QrToken == code, cancellationToken);

        if (ticket == null)
        {
            await AddScanLogAsync(null, code, null, staffUserId, staff.HomeStationId,
                ScanPurpose.Activation, ScanResult.InvalidCode, source, cancellationToken);
            throw new TravelException(404, "InvalidCode", "The scanned code does not match a ticket.");
        }

        if (ticket.Status == TicketStatus.Activated)
        {
            await AddScanLogAsync(ticket.Id, code, ticket.TrainRunId, staffUserId, staff.HomeStationId,
                ScanPurpose.Activation, ScanResult.AlreadyActivated, source, cancellationToken);
            var details = await ToCashierTicketAsync(ticket, cancellationToken);
            throw new TravelException(409, "AlreadyActivated", "This ticket has already been activated.",
                new { ticket = details });
        }

        if (ticket.Status == TicketStatus.AutoCancelled)
        {
            var fineAmount = ticket.Fines.Where(fine => !fine.IsSettled).Sum(fine => fine.Amount);
            await AddScanLogAsync(ticket.Id, code, ticket.TrainRunId, staffUserId, staff.HomeStationId,
                ScanPurpose.Activation, fineAmount > 0 ? ScanResult.FineDue : ScanResult.Expired,
                source, cancellationToken);
            if (fineAmount > 0)
            {
                throw new TravelException(422, "FineDue",
                    "A fine must be collected before this ticket can be activated.",
                    new { ticketId = ticket.Id, fineAmount, reason = "Not activated in time" });
            }
            throw new TravelException(422, "TicketAutoCancelled",
                "This ticket was automatically cancelled and cannot be reactivated.",
                new { ticketId = ticket.Id, fineAmount = 0m });
        }

        if (ticket.Status != TicketStatus.PendingActivation)
        {
            await AddScanLogAsync(ticket.Id, code, ticket.TrainRunId, staffUserId, staff.HomeStationId,
                ScanPurpose.Activation, ScanResult.Cancelled, source, cancellationToken);
            throw new TravelException(422, "TicketCancelled", "This ticket is no longer valid.");
        }
        if (ticket.TrainRun.Status is TrainRunStatus.Cancelled or TrainRunStatus.Completed)
        {
            await AddScanLogAsync(ticket.Id, code, ticket.TrainRunId, staffUserId, staff.HomeStationId,
                ScanPurpose.Activation, ScanResult.Cancelled, source, cancellationToken);
            throw new TravelException(422, "TripRunUnavailable", "This train run is cancelled or completed.");
        }

        var departure = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
        if (DateTime.UtcNow >= departure.AddMinutes(-30))
        {
            await AddScanLogAsync(ticket.Id, code, ticket.TrainRunId, staffUserId, staff.HomeStationId,
                ScanPurpose.Activation, ScanResult.Expired, source, cancellationToken);
            throw new TravelException(422, "CutoffPassed", "The activation cutoff has passed.");
        }

        await AddScanLogAsync(ticket.Id, code, ticket.TrainRunId, staffUserId, staff.HomeStationId,
            ScanPurpose.Activation, ScanResult.ReadyForActivation, source, cancellationToken);
        return new CashierScanDto(
            await ToCashierTicketAsync(ticket, cancellationToken),
            CanActivate: true,
            FineDue: false,
            Warnings: ["Verify the passenger's identity before activation."]);
    }

    public async Task<TicketActivationDto> ActivateAsync(
        Guid staffUserId,
        Guid ticketId,
        ActivateTicketRequest request,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        await GetOpenShiftAsync(staff, cancellationToken);
        var source = ParseScanSource(request.Source);
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        var ticket = await TicketDetailsQuery()
            .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
        if (ticket == null)
            throw new TravelException(404, "TicketNotFound", "Ticket not found.");
        var collectedFine = 0m;

        if (ticket.Status == TicketStatus.Activated)
            throw new TravelException(409, "AlreadyActivated", "This ticket has already been activated.",
                new { ticket.ActivatedAtUtc, ticket.ActivationStationId, ticket.ActivationWindowId });
        if (ticket.Status == TicketStatus.AutoCancelled)
        {
            var autoCancelledDeparture = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
            if (DateTime.UtcNow >= autoCancelledDeparture)
                throw new TravelException(422, "TripDeparted", "The train run has already departed.");

            var seatSold = await _db.Tickets.AsNoTracking().AnyAsync(item =>
                item.Id != ticket.Id &&
                item.SeatId == ticket.SeatId &&
                (item.Status == TicketStatus.PendingActivation ||
                 item.Status == TicketStatus.Activated ||
                 item.Status == TicketStatus.Completed),
                cancellationToken);
            if (seatSold)
                throw new TravelException(409, "SeatUnavailable", "The seat is no longer available.");

            var unpaidFines = ticket.Fines.Where(fine => !fine.IsSettled).ToList();
            var fineAmount = unpaidFines.Sum(fine => fine.Amount);
            if (fineAmount > 0 && !request.CollectFine)
                throw new TravelException(422, "FineNotCollected", "Collect the fine before reactivating this ticket.");
            if (request.CollectFine)
            {
                collectedFine = fineAmount;
                foreach (var fine in unpaidFines)
                {
                    fine.IsSettled = true;
                    fine.SettledAtUtc = DateTime.UtcNow;
                    fine.SettledByStaffUserId = staffUserId;
                }
            }
        }
        else if (ticket.Status != TicketStatus.PendingActivation)
            throw new TravelException(422, "TicketCancelled", "This ticket is no longer valid.");
        if (ticket.TrainRun.Status is TrainRunStatus.Cancelled or TrainRunStatus.Completed)
            throw new TravelException(422, "TripRunUnavailable", "This train run is cancelled or completed.");
        if (!request.IdVerified)
        {
            await AddScanLogAsync(ticket.Id, ticket.QrToken, ticket.TrainRunId, staffUserId,
                staff.HomeStationId, ScanPurpose.Activation, ScanResult.IdentityNotVerified,
                source, cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            throw new TravelException(400, "IdVerificationRequired", "Confirm that the passenger's identity document was checked.");
        }
        if (!request.NameMatches)
        {
            await AddScanLogAsync(ticket.Id, ticket.QrToken, ticket.TrainRunId, staffUserId,
                staff.HomeStationId, ScanPurpose.Activation, ScanResult.IdentityMismatch,
                source, cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            throw new TravelException(422, "IdentityMismatch", "The passenger name does not match the ticket. Activation is blocked.");
        }

        var departure = TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
        if (DateTime.UtcNow >= departure.AddMinutes(-30))
        {
            await AddScanLogAsync(ticket.Id, ticket.QrToken, ticket.TrainRunId, staffUserId,
                staff.HomeStationId, ScanPurpose.Activation, ScanResult.Expired,
                source, cancellationToken);
            await transaction.CommitAsync(cancellationToken);
            throw new TravelException(422, "CutoffPassed", "The activation cutoff has passed.");
        }

        var now = DateTime.UtcNow;
        ticket.Status = TicketStatus.Activated;
        ticket.Booking.Status = BookingStatus.Confirmed;
        ticket.Booking.CancelledAtUtc = null;
        ticket.ActivatedAtUtc = now;
        ticket.ActivatedByStaffUserId = staffUserId;
        ticket.ActivationStationId = staff.HomeStationId;
        ticket.ActivationWindowId = staff.TicketWindowId;

        var otherUnactivatedTickets = await _db.Tickets.AnyAsync(item =>
            item.BookingId == ticket.BookingId &&
            item.Id != ticket.Id &&
            item.Status != TicketStatus.Activated &&
            item.Status != TicketStatus.Completed,
            cancellationToken);
        if (!otherUnactivatedTickets)
        {
            var saleTransactions = await _db.CashierTransactions
                .Where(item =>
                    item.BookingId == ticket.BookingId &&
                    item.Type == CashierTransactionType.Sale &&
                    item.Status == "Waiting")
                .ToListAsync(cancellationToken);
            foreach (var saleTransaction in saleTransactions)
                saleTransaction.Status = "Activated";
        }

        var shift = await GetOpenShiftAsync(staff, cancellationToken);
        _db.CashierTransactions.Add(new CashierTransaction
        {
            ShiftId = shift.Id,
            CashierUserId = staffUserId,
            Type = CashierTransactionType.Activation,
            Reference = ticket.Booking.Reference,
            Amount = ticket.Price,
            Status = "Activated",
            BookingId = ticket.BookingId,
            TicketId = ticket.Id,
            PassengerName = ticket.PassengerFullName
        });
        if (collectedFine > 0)
        {
            _db.CashierTransactions.Add(new CashierTransaction
            {
                ShiftId = shift.Id,
                CashierUserId = staffUserId,
                Type = CashierTransactionType.Fine,
                Reference = ticket.Booking.Reference,
                Amount = collectedFine,
                Status = "Collected",
                BookingId = ticket.BookingId,
                TicketId = ticket.Id,
                PassengerName = ticket.PassengerFullName
            });
        }
        await AddScanLogAsync(ticket.Id, ticket.QrToken, ticket.TrainRunId, staffUserId,
            staff.HomeStationId, ScanPurpose.Activation, ScanResult.Success,
            source, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new TicketActivationDto(
            await ToCashierTicketAsync(ticket, cancellationToken),
            ToOffset(now),
            staffUserId,
            $"Window {staff.TicketWindow!.Number}",
            staff.HomeStation.NameEn);
    }

    public async Task<CashierBookingCancellationDto> CancelBookingAsync(
        Guid staffUserId,
        string reference,
        CancelCashierBookingRequest request,
        string? idempotencyKey,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        await GetOpenShiftAsync(staff, cancellationToken);
        if (string.IsNullOrWhiteSpace(idempotencyKey) || idempotencyKey.Length > 128)
            throw new TravelException(400, "InvalidIdempotencyKey", "A valid Idempotency-Key header is required.");

        if (string.IsNullOrWhiteSpace(request.Reason))
            throw new TravelException(400, "CancellationReasonRequired", "Choose a cancellation reason.");
        var reason = request.Reason.Trim();
        if (!reason.Equals("PassengerRequest", StringComparison.OrdinalIgnoreCase) &&
            !reason.Equals("PlansChanged", StringComparison.OrdinalIgnoreCase) &&
            !reason.Equals("Other", StringComparison.OrdinalIgnoreCase))
            throw new TravelException(400, "InvalidCancellationReason", "Cancellation reason is invalid.");
        if (reason.Equals("Other", StringComparison.OrdinalIgnoreCase) &&
            (string.IsNullOrWhiteSpace(request.Comment) || request.Comment.Length > 200))
            throw new TravelException(400, "InvalidCancellationComment", "Other requires a comment of up to 200 characters.");
        var normalizedComment = reason.Equals("Other", StringComparison.OrdinalIgnoreCase)
            ? request.Comment?.Trim()
            : null;
        var normalizedReference = reference.Trim();
        var requestHash = Convert.ToHexString(SHA256.HashData(
            Encoding.UTF8.GetBytes(normalizedReference + "|" + reason + "|" + normalizedComment)));

        var booking = await _db.Bookings
            .AsSplitQuery()
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.Seat)
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.FromStop)
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.Fines)
            .Include(item => item.Tickets).ThenInclude(ticket => ticket.TrainRun)
                .ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Route)
                .ThenInclude(route => route.Stops)
            .SingleOrDefaultAsync(item => item.Reference == normalizedReference, cancellationToken);
        if (booking == null)
            throw new TravelException(404, "BookingNotFound", "No booking was found with that reference.");

        var priorCancellation = await _db.CashierTransactions.AsNoTracking()
            .Where(transaction =>
                transaction.Type == CashierTransactionType.Cancellation &&
                transaction.Reference == normalizedReference &&
                transaction.IdempotencyKey == idempotencyKey)
            .OrderBy(transaction => transaction.CreatedAtUtc)
            .FirstOrDefaultAsync(cancellationToken);
        if (priorCancellation != null)
        {
            if (priorCancellation.IdempotencyRequestHash != requestHash)
                throw new TravelException(409, "IdempotencyKeyInUse",
                    "This Idempotency-Key was already used for a different cancellation.");
            return new CashierBookingCancellationDto(
                normalizedReference,
                priorCancellation.Amount,
                ToOffset(priorCancellation.CreatedAtUtc),
                booking.Tickets.Where(ticket => ticket.Status == TicketStatus.Cancelled)
                    .Select(ticket => ticket.Id).ToList());
        }

        var now = DateTime.UtcNow;
        foreach (var ticket in booking.Tickets)
        {
            if (ticket.Status == TicketStatus.AutoCancelled)
                throw new TravelException(422, "TicketAutoCancelled", "An automatically cancelled ticket cannot be refunded.");
            if (ticket.Status == TicketStatus.Activated)
                throw new TravelException(422, "TicketActivated", "An activated ticket cannot be refunded.");
            if (ticket.Status == TicketStatus.Completed)
                throw new TravelException(422, "TicketCompleted", "A completed ticket cannot be refunded.");
            if (ticket.Status != TicketStatus.PendingActivation)
                throw new TravelException(422, "TicketNotCancellable", "This ticket cannot be cancelled.");

            var departure = await TicketDepartureUtcAsync(ticket, cancellationToken);
            if (now >= departure.AddMinutes(-30))
                throw new TravelException(422, "CutoffPassed", "The cancellation cutoff has passed.");
        }

        var refundAmount = booking.Tickets.Sum(ticket => ticket.Price);
        await using var transaction = await _db.Database.BeginTransactionAsync(
            System.Data.IsolationLevel.Serializable, cancellationToken);
        booking.Status = BookingStatus.Cancelled;
        booking.CancelledAtUtc = now;
        booking.CancellationReasonText = reason;
        booking.CancellationComment = normalizedComment;
        foreach (var ticket in booking.Tickets)
        {
            ticket.Status = TicketStatus.Cancelled;
            ticket.CancellationReason = CancellationReason.UserRequested;
            ticket.CancelledAtUtc = now;
        }

        var shift = await GetOpenShiftAsync(staff, cancellationToken);
        _db.CashierTransactions.Add(new CashierTransaction
        {
            ShiftId = shift.Id,
            CashierUserId = staffUserId,
            Type = CashierTransactionType.Cancellation,
            Reference = normalizedReference,
            Amount = refundAmount,
            Status = "Refunded",
            BookingId = booking.Id,
            IdempotencyKey = idempotencyKey,
            IdempotencyRequestHash = requestHash,
            PassengerName = string.Join(", ", booking.Tickets.Select(ticket => ticket.PassengerFullName).Distinct())
        });
        await _db.SaveChangesAsync(cancellationToken);
        await transaction.CommitAsync(cancellationToken);

        return new CashierBookingCancellationDto(
            normalizedReference,
            refundAmount,
            ToOffset(now),
            booking.Tickets.Select(ticket => ticket.Id).ToList());
    }

    public async Task<IReadOnlyList<CashierTransactionDto>> GetTransactionsAsync(
        Guid staffUserId,
        string status,
        string? search,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        var shift = await GetOpenShiftAsync(staff, cancellationToken);
        var query = _db.CashierTransactions.AsNoTracking()
            .Where(transaction => transaction.ShiftId == shift.Id);
        if (!status.Equals("All", StringComparison.OrdinalIgnoreCase))
        {
            if (status.Equals("Waiting", StringComparison.OrdinalIgnoreCase))
            {
                query = query.Where(transaction =>
                    transaction.Type == CashierTransactionType.Sale &&
                    _db.Tickets.Any(ticket =>
                        ticket.BookingId == transaction.BookingId &&
                        ticket.Status == TicketStatus.PendingActivation));
            }
            else
            {
                var transactionType = status switch
                {
                    _ when status.Equals("Activated", StringComparison.OrdinalIgnoreCase) => CashierTransactionType.Activation,
                    _ when status.Equals("Cancelled", StringComparison.OrdinalIgnoreCase) => CashierTransactionType.Cancellation,
                    _ => (CashierTransactionType?)null
                };
                if (transactionType is CashierTransactionType type)
                    query = query.Where(transaction => transaction.Type == type);
                else
                    throw new TravelException(400, "InvalidStatus", "Status must be All, Waiting, Activated or Cancelled.");
            }
        }

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim();
            if (term.Length < 2)
                throw new TravelException(400, "InvalidSearch", "Search text must contain at least 2 characters.");
            query = query.Where(transaction =>
                transaction.Reference.Contains(term) ||
                (transaction.PassengerName != null && transaction.PassengerName.Contains(term)));
        }

        var items = await query.OrderByDescending(transaction => transaction.CreatedAtUtc)
            .ToListAsync(cancellationToken);
        return items.Select(transaction => new CashierTransactionDto(
            transaction.Id,
            transaction.Type.ToString(),
            transaction.Reference,
            ToOffset(transaction.CreatedAtUtc),
            transaction.Amount,
            transaction.Status,
            transaction.BookingId,
            transaction.TicketId)).ToList();
    }

    public async Task<CashierReleasedSeatDto?> GetReleasedSeatAsync(
        Guid ticketId,
        CancellationToken cancellationToken = default)
    {
        var ticket = await _db.Tickets.AsNoTracking()
            .Include(item => item.Seat).ThenInclude(seat => seat.Carriage)
            .SingleOrDefaultAsync(item => item.Id == ticketId, cancellationToken);
        return ticket == null
            ? null
            : new CashierReleasedSeatDto(
                ticket.TrainRunId,
                ticket.SeatId,
                ticket.Seat.Carriage.Number);
    }

    public async Task<CashierShiftDto> GetCurrentShiftAsync(
        Guid staffUserId,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        var shift = await GetOpenShiftAsync(staff, cancellationToken);
        return await ToShiftDtoAsync(staff, shift, cancellationToken);
    }

    public async Task<CloseCashierShiftDto> CloseShiftAsync(
        Guid staffUserId,
        Guid shiftId,
        CloseCashierShiftRequest request,
        CancellationToken cancellationToken = default)
    {
        var staff = await GetCashierAsync(staffUserId, cancellationToken);
        var shift = await _db.CashierShifts
            .SingleOrDefaultAsync(item =>
                item.Id == shiftId &&
                item.CashierUserId == staffUserId &&
                item.ClosedAtUtc == null,
                cancellationToken);
        if (shift == null)
            throw new TravelException(409, "NoOpenShift", "There is no open shift for this cashier.");
        if (request.CountedCash < 0)
            throw new TravelException(400, "InvalidCountedCash", "Counted cash cannot be negative.");

        var shiftSummary = await ToShiftDtoAsync(staff, shift, cancellationToken);
        var difference = request.CountedCash - shiftSummary.ExpectedCash;
        if (difference != 0 && string.IsNullOrWhiteSpace(request.DifferenceNote))
            throw new TravelException(400, "DifferenceNoteRequired", "Enter a note when counted cash differs from expected cash.");

        shift.CountedCash = request.CountedCash;
        shift.ClosingDifferenceNote = request.DifferenceNote?.Trim();
        shift.ClosedAtUtc = DateTime.UtcNow;
        await _db.SaveChangesAsync(cancellationToken);
        var closed = await ToShiftDtoAsync(staff, shift, cancellationToken);
        return new CloseCashierShiftDto(closed, difference);
    }

    private async Task<CashierShift> GetOpenShiftAsync(
        Staff staff,
        CancellationToken cancellationToken)
    {
        var openShifts = await _db.CashierShifts
            .Where(item =>
                item.CashierUserId == staff.UserId &&
                item.TicketWindowId == staff.TicketWindowId &&
                item.ClosedAtUtc == null)
            .Take(2)
            .ToListAsync(cancellationToken);
        if (openShifts.Count > 1)
            throw new TravelException(
                409,
                "MultipleOpenShifts",
                "More than one open shift exists for this cashier and window. Contact an administrator.");
        if (openShifts.Count == 0)
            throw new TravelException(409, "NoOpenShift", "There is no open shift for this cashier.");
        return openShifts[0];
    }

    private async Task<CashierShiftDto> ToShiftDtoAsync(
        Staff staff,
        CashierShift shift,
        CancellationToken cancellationToken)
    {
        var totals = await _db.CashierTransactions.AsNoTracking()
            .Where(transaction => transaction.ShiftId == shift.Id)
            .GroupBy(transaction => transaction.ShiftId)
            .Select(group => new
            {
                Sales = group.Sum(transaction =>
                    transaction.Type == CashierTransactionType.Sale ? transaction.Amount : 0m),
                Fines = group.Sum(transaction =>
                    transaction.Type == CashierTransactionType.Fine ? transaction.Amount : 0m),
                Refunds = group.Sum(transaction =>
                    transaction.Type == CashierTransactionType.Cancellation ? transaction.Amount : 0m),
                Sold = group.Count(transaction => transaction.Type == CashierTransactionType.Sale),
                Cancelled = group.Count(transaction => transaction.Type == CashierTransactionType.Cancellation),
                FineCount = group.Count(transaction => transaction.Type == CashierTransactionType.Fine)
            })
            .SingleOrDefaultAsync(cancellationToken);

        var sales = totals?.Sales ?? 0m;
        var fines = totals?.Fines ?? 0m;
        var refunds = totals?.Refunds ?? 0m;
        var sold = totals?.Sold ?? 0;
        var cancelled = totals?.Cancelled ?? 0;
        var fineCount = totals?.FineCount ?? 0;

        var activatedTicketIds = _db.CashierTransactions.AsNoTracking()
            .Where(transaction =>
                transaction.ShiftId == shift.Id &&
                transaction.Type == CashierTransactionType.Activation &&
                transaction.TicketId.HasValue)
            .Select(transaction => transaction.TicketId!.Value)
            .Distinct();
        var activated = await activatedTicketIds.CountAsync(cancellationToken);

        var cairoToday = DateOnly.FromDateTime(
            TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, CairoTimeZone));
        var waiting = await _db.Tickets.AsNoTracking().CountAsync(ticket =>
            ticket.Status == TicketStatus.PendingActivation &&
            ticket.TrainRun.TravelDate >= cairoToday &&
            ticket.Booking.CreatedByStaffUserId == staff.UserId &&
            !activatedTicketIds.Contains(ticket.Id),
            cancellationToken);

        var expected = shift.OpeningCash + sales + fines - refunds;

        return new CashierShiftDto(
            shift.Id,
            ToOffset(shift.OpenedAtUtc),
            shift.ClosedAtUtc is DateTime closedAt ? ToOffset(closedAt) : null,
            staff.HomeStation.NameEn,
            staff.TicketWindow!.Number,
            staff.User.FullName,
            shift.OpeningCash,
            sales,
            fines,
            refunds,
            expected,
            sold,
            activated,
            waiting,
            fineCount,
            cancelled);
    }

    private async Task<DateTime> TicketDepartureUtcAsync(
        Ticket ticket,
        CancellationToken cancellationToken)
    {
        if (ticket.TrainRun != null && ticket.FromStop != null)
            return TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop);
        var loaded = await TicketDetailsQuery()
            .SingleAsync(item => item.Id == ticket.Id, cancellationToken);
        return TravelService.GetDepartureDateTime(loaded.TrainRun, loaded.FromStop);
    }

    private async Task<Staff> GetCashierAsync(Guid userId, CancellationToken cancellationToken)
    {
        var staff = await _db.StaffMembers.AsNoTracking()
            .Include(item => item.User)
            .Include(item => item.HomeStation)
            .Include(item => item.TicketWindow)
            .SingleOrDefaultAsync(item => item.UserId == userId, cancellationToken);
        if (staff == null || staff.Role != StaffRole.Cashier || !staff.IsActive || !staff.User.IsActive)
            throw new TravelException(403, "NotCashier", "An active cashier profile is required.");
        if (!staff.HomeStation.IsActive ||
            staff.TicketWindow == null ||
            !staff.TicketWindow.IsActive ||
            staff.TicketWindow.StationId != staff.HomeStationId)
        {
            throw new TravelException(403, "StaffNotAssigned", "The cashier's station or ticket window assignment is inactive.");
        }

        return staff;
    }

    private IQueryable<Ticket> TicketDetailsQuery() =>
        _db.Tickets
            .Include(ticket => ticket.Booking)
            .Include(ticket => ticket.Fines)
            .Include(ticket => ticket.Seat).ThenInclude(seat => seat.Carriage)
            .Include(ticket => ticket.TrainRun).ThenInclude(run => run.TrainSchedule).ThenInclude(schedule => schedule.Train)
            .Include(ticket => ticket.FromStop).ThenInclude(stop => stop.Station)
            .Include(ticket => ticket.ToStop).ThenInclude(stop => stop.Station);

    private async Task<CashierTicketDto> ToCashierTicketAsync(
        Ticket ticket,
        CancellationToken cancellationToken)
    {
        var results = await ToCashierTicketsAsync([ticket], cancellationToken);
        return results[0];
    }

    private async Task<IReadOnlyList<CashierTicketDto>> ToCashierTicketsAsync(
        IReadOnlyCollection<Ticket> tickets,
        CancellationToken cancellationToken)
    {
        var uniqueTickets = tickets
            .GroupBy(ticket => ticket.Id)
            .Select(group => group
                .OrderByDescending(ticket => ticket.Status == TicketStatus.Activated)
                .ThenByDescending(ticket => ticket.ActivatedAtUtc)
                .First())
            .ToList();
        var stationIds = uniqueTickets
            .Where(ticket => ticket.ActivationStationId.HasValue)
            .Select(ticket => ticket.ActivationStationId!.Value)
            .Distinct()
            .ToArray();
        var windowIds = uniqueTickets
            .Where(ticket => ticket.ActivationWindowId.HasValue)
            .Select(ticket => ticket.ActivationWindowId!.Value)
            .Distinct()
            .ToArray();
        var stationNames = stationIds.Length == 0
            ? new Dictionary<Guid, string>()
            : await _db.Stations.AsNoTracking()
                .Where(station => stationIds.Contains(station.Id))
                .ToDictionaryAsync(station => station.Id, station => station.NameEn, cancellationToken);
        var windowNumbers = windowIds.Length == 0
            ? new Dictionary<Guid, int>()
            : await _db.TicketWindows.AsNoTracking()
                .Where(window => windowIds.Contains(window.Id))
                .ToDictionaryAsync(window => window.Id, window => window.Number, cancellationToken);

        return uniqueTickets.Select(ticket =>
        {
            var stationName = ticket.ActivationStationId is Guid stationId &&
                stationNames.TryGetValue(stationId, out var name)
                    ? name
                    : null;
            var windowNumber = ticket.ActivationWindowId is Guid windowId &&
                windowNumbers.TryGetValue(windowId, out var number)
                    ? (int?)number
                    : null;
            return ToCashierTicketDto(ticket, stationName, windowNumber);
        }).ToList();
    }

    private static CashierTicketDto ToCashierTicketDto(
        Ticket ticket,
        string? stationName,
        int? windowNumber)
    {
        return new CashierTicketDto(
            ticket.Id,
            ticket.Booking.Reference,
            ticket.Status.ToString(),
            ticket.PassengerFullName,
            ticket.TrainRun.TrainSchedule.Train.Number,
            ticket.TrainRun.TravelDate,
            ticket.FromStop.Station.NameEn,
            ticket.ToStop.Station.NameEn,
            ToOffset(TravelService.GetDepartureDateTime(ticket.TrainRun, ticket.FromStop)),
            ticket.Seat.Carriage.Number,
            ticket.Seat.Number,
            ticket.Fines.Where(fine => !fine.IsSettled).Sum(fine => fine.Amount),
            ticket.Fines.Select(fine => new CashierFineDto(
                fine.Id,
                fine.Amount,
                fine.IsSettled,
                fine.SettledAtUtc is DateTime settledAt ? ToOffset(settledAt) : null)).ToList(),
            ticket.ActivatedAtUtc is DateTime activatedAt ? ToOffset(activatedAt) : null,
            stationName,
            windowNumber,
            ticket.Price,
            ticket.PassengerNationalId,
            ticket.PassengerPassportNumber,
            ticket.PassengerNationality,
            ticket.PassengerType.ToString(),
            null);
    }

    private async Task AddScanLogAsync(
        Guid? ticketId,
        string? rawCode,
        Guid? trainRunId,
        Guid staffUserId,
        Guid? stationId,
        ScanPurpose purpose,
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
            StationId = stationId,
            Purpose = purpose,
            Result = result,
            Source = source
        }, cancellationToken);
        await _db.SaveChangesAsync(cancellationToken);
    }

    internal static ScanSource ParseScanSource(string source)
    {
        if (!Enum.TryParse<ScanSource>(source, true, out var result) || !Enum.IsDefined(result))
            throw new TravelException(400, "InvalidScanSource", "Scan source must be QrCamera or ManualEntry.");
        return result;
    }

    internal static DateTimeOffset ToOffset(DateTime value) =>
        new(DateTime.SpecifyKind(value, DateTimeKind.Utc));

    private static (DateTime DayStartUtc, DateTime NextDayStartUtc) GetCairoDayBounds()
    {
        var cairoNow = TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, CairoTimeZone);
        var localStart = DateTime.SpecifyKind(cairoNow.Date, DateTimeKind.Unspecified);
        var localEnd = localStart.AddDays(1);
        return (
            TimeZoneInfo.ConvertTimeToUtc(localStart, CairoTimeZone),
            TimeZoneInfo.ConvertTimeToUtc(localEnd, CairoTimeZone));
    }
}
