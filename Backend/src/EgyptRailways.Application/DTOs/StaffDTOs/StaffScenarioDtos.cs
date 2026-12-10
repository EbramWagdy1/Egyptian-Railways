using System.ComponentModel.DataAnnotations;

namespace EgyptRailways.Application.DTOs.StaffDTOs;

/// <summary>Credentials and assigned counter context used by a staff member to sign in.</summary>
public sealed record StaffLoginRequest
{
    [Required, StringLength(30)]
    public required string EmployeeCode { get; init; }

    [Required, MinLength(6)]
    public required string Password { get; init; }

    public string? Role { get; init; }

    public Guid? StationId { get; init; }

    public Guid? WindowId { get; init; }
}

/// <summary>Authentication tokens and the staff member's validated station/window assignment.</summary>
public sealed record StaffLoginResponse(
    string AccessToken,
    string RefreshToken,
    string Role,
    Guid StationId,
    Guid? WindowId);

/// <summary>Administrator request to create a cashier or conductor account and staff profile.</summary>
public sealed record CreateStaffRequest
{
    [Required, EmailAddress, StringLength(256)]
    public required string Email { get; init; }

    [Required, StringLength(256)]
    public required string UserName { get; init; }

    [Required, StringLength(200)]
    public required string FullName { get; init; }

    [Required, StringLength(30)]
    public required string PhoneNumber { get; init; }

    [Required, StringLength(30)]
    public required string EmployeeCode { get; init; }

    [Required, MinLength(6)]
    public required string Password { get; init; }

    [Required]
    public required string Role { get; init; }

    [Required]
    public Guid HomeStationId { get; init; }

    public Guid? TicketWindowId { get; init; }
}

/// <summary>Staff profile returned to administrators.</summary>
public sealed record StaffProfileDto(
    Guid UserId,
    string EmployeeCode,
    string FullName,
    string? Email,
    string Role,
    Guid HomeStationId,
    string HomeStation,
    Guid? TicketWindowId,
    int? WindowNumber,
    bool IsActive);

/// <summary>Administrator request to assign a conductor to a run and carriage.</summary>
public sealed record CreateConductorAssignmentRequest
{
    [Required]
    public Guid StaffUserId { get; init; }

    [Required]
    public Guid TrainRunId { get; init; }

    public Guid? CarriageId { get; init; }
}

/// <summary>Conductor assignment details.</summary>
public sealed record ConductorAssignmentDto(
    Guid Id,
    Guid StaffUserId,
    string EmployeeCode,
    Guid TrainRunId,
    string TrainNumber,
    DateOnly TravelDate,
    Guid CarriageId,
    int CarriageNumber);

/// <summary>Cashier request to validate a scanned ticket code.</summary>
public sealed record StaffTicketScanRequest
{
    [Required, StringLength(200)]
    public required string Code { get; init; }

    [Required]
    public string Source { get; init; } = "QrCamera";
}

/// <summary>Cashier dashboard counts and recent ticket activations.</summary>
public sealed record CashierDashboardDto(
    string Station,
    string Window,
    int ActivatedToday,
    int WaitingForActivation,
    IReadOnlyList<CashierRecentActivityDto> RecentActivity,
    DateTimeOffset? ShiftOpenedAt = null,
    DateTimeOffset? ShiftEndsAt = null,
    string? ShiftLabel = null);

/// <summary>A recent ticket activation at a cashier's station.</summary>
public sealed record CashierRecentActivityDto(
    string PassengerName,
    string TrainNumber,
    int CarriageNumber,
    int SeatNumber,
    DateTimeOffset ActivatedAt,
    int? WindowNumber);

/// <summary>Passenger ticket details displayed to a cashier before activation.</summary>
public sealed record CashierTicketDto(
    Guid TicketId,
    string BookingReference,
    string Status,
    string PassengerName,
    string TrainNumber,
    DateOnly TravelDate,
    string FromStation,
    string ToStation,
    DateTimeOffset Departure,
    int CarriageNumber,
    int SeatNumber,
    decimal OutstandingFineAmount,
    IReadOnlyList<CashierFineDto> Fines,
    DateTimeOffset? ActivatedAt,
    string? ActivatedAtStation,
    int? ActivatedAtWindow,
    decimal Price = 0, 
    string? NationalId = null,
    string? PassportNumber = null,
    string? Nationality = null,
    string? PassengerType = null,
    string? PaymentMethod = null
);

/// <summary>Fine details available for cashier settlement.</summary>
public sealed record CashierFineDto(
    Guid FineId,
    decimal Amount,
    bool IsSettled,
    DateTimeOffset? SettledAt);

/// <summary>Ticket lookup results for a booking reference.</summary>
public sealed record CashierBookingLookupDto(
    string BookingReference,
    IReadOnlyList<CashierTicketDto> Tickets);

/// <summary>Result of a cashier ticket scan.</summary>
public sealed record CashierScanDto(
    CashierTicketDto Ticket,
    bool CanActivate,
    bool FineDue,
    IReadOnlyList<string> Warnings);

/// <summary>Cashier attestation and result for activating a ticket.</summary>
public sealed record ActivateTicketRequest
{
    public required bool IdVerified { get; init; }
    public required bool NameMatches { get; init; }

    public string Source { get; init; } = "ManualEntry";
    public bool CollectFine { get; init; }
}

/// <summary>Ticket activation details.</summary>
public sealed record TicketActivationDto(
    CashierTicketDto Ticket,
    DateTimeOffset ActivatedAt,
    Guid ActivatedBy,
    string Window,
    string Station);

/// <summary>Fine settlement details.</summary>
public sealed record CancelCashierBookingRequest(
    string Reason,
    string? Comment);

public sealed record CashierBookingCancellationDto(
    string BookingReference,
    decimal RefundAmount,
    DateTimeOffset CancelledAt,
    IReadOnlyList<Guid> ReleasedTicketIds);

public sealed record CashierTransactionDto(
    Guid Id,
    string Type,
    string Reference,
    DateTimeOffset Time,
    decimal Amount,
    string Status,
    Guid? BookingId,
    Guid? TicketId);

public sealed record CashierShiftDto(
    Guid ShiftId,
    DateTimeOffset OpenedAt,
    DateTimeOffset? ClosedAt,
    string Station,
    int WindowNumber,
    string CashierName,
    decimal OpeningCash,
    decimal Sales,
    decimal FinesCollected,
    decimal Refunds,
    decimal ExpectedCash,
    int Sold,
    int Activated,
    int WaitingForActivation,
    int Fines,
    int Cancelled);

public sealed record CloseCashierShiftRequest(
    decimal CountedCash,
    string? DifferenceNote);

public sealed record CloseCashierShiftDto(
    CashierShiftDto Shift,
    decimal Difference);

public sealed record CashierReleasedSeatDto(
    Guid TripRunId,
    Guid SeatId,
    int CarriageNumber);

/// <summary>Conductor's assigned run and carriage with passenger check counts.</summary>
public sealed record ConductorDashboardDto(
    Guid TripRunId,
    string TrainNumber,
    string Route,
    List<int> CarriageNumbers,
    DateTimeOffset Departure,
    int Checked,
    int Total,
    int NotChecked,
    int Inactive);

/// <summary>Conductor scan request using a QR token or a selected ticket from a manual lookup.</summary>
public sealed record ConductorScanRequest
{
    [StringLength(200)]
    public string? Code { get; init; }

    public Guid? TicketId { get; init; }

    [Required]
    public Guid TripRunId { get; init; }

    [Required]
    public string Source { get; init; } = "QrCamera";
}

/// <summary>Result of validating a passenger ticket onboard.</summary>
public sealed record ConductorScanDto(
    string Result,
    ConductorTicketSummaryDto Ticket,
    DateTimeOffset? CheckedAt,
    bool AlreadyChecked,
    IReadOnlyList<string> Warnings,
    decimal FineAmount);

/// <summary>Passenger ticket details visible to an assigned conductor.</summary>
public sealed record ConductorTicketSummaryDto(
    Guid TicketId,
    string BookingReference,
    string Status,
    string PassengerName,
    string TrainNumber,
    DateOnly TravelDate,
    string FromStation,
    string ToStation,
    DateTimeOffset Departure,
    int CarriageNumber,
    int SeatNumber);

/// <summary>Passenger entry in a conductor's assigned carriage manifest.</summary>
public sealed record ConductorPassengerDto(
    Guid TicketId,
    string BookingReference,
    int SeatNumber,
    string PassengerName,
    string Status,
    DateTimeOffset? CheckedAt);

/// <summary>Conductor note details shown to staff.</summary>
public sealed record ConductorTicketDto(
    ConductorTicketSummaryDto Ticket,
    bool IsChecked,
    DateTimeOffset? CheckedAt,
    decimal OutstandingFineAmount);

/// <summary>Conductor request to save an incident note for an assigned run.</summary>
public sealed record CreateConductorNoteRequest
{
    [Required]
    public Guid TrainRunId { get; init; }

    public Guid? TicketId { get; init; }

    [Required, StringLength(1000)]
    public required string Text { get; init; }
}

/// <summary>Saved conductor incident note.</summary>
public sealed record ConductorNoteDto(
    Guid Id,
    Guid TrainRunId,
    Guid? TicketId,
    string Text,
    DateTimeOffset CreatedAt);
