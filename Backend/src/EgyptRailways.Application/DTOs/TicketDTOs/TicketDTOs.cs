using EgyptRailways.Application.DTOs.TravelDTOs;

namespace EgyptRailways.Application.DTOs.TicketDTOs;

public sealed record PageDto<T>(
    IReadOnlyList<T> Items,
    int Page,
    int PageSize,
    int TotalCount);

public sealed record BookingTicketSummaryDto(
    Guid TicketId,
    string Status,
    int CarriageNumber,
    int SeatNumber);

public sealed record BookingSummaryDto(
    string Reference,
    string Status,
    Guid TripRunId,
    string TrainNumber,
    string TrainName,
    string FromStation,
    string ToStation,
    DateTime Departure,
    DateTime Arrival,
    IReadOnlyList<BookingTicketSummaryDto> Tickets,
    ReturnSuggestionDto? ReturnSuggestion);

public sealed record FineDto(
    Guid FineId,
    decimal Amount,
    Guid TicketId,
    DateTime TripDate,
    string Reason);

public sealed record TicketRatingDto(byte Stars);
public sealed record SubmitTicketRatingRequest(
    byte Stars,
    IReadOnlyList<string>? Tags,
    string? Comment);
public sealed record TicketRatingSubmissionDto(
    byte Stars,
    IReadOnlyList<string> Tags,
    int PointsAwarded);

public sealed record TicketDetailsDto(
    Guid TicketId,
    string BookingReference,
    string Status,
    string QrToken,
    string TrainNumber,
    string TrainName,
    int CarriageNumber,
    int SeatNumber,
    string FromStation,
    string ToStation,
    DateTime Departure,
    DateTime ActivationCutoff,
    string PassengerName,
    TicketRatingDto? Rating);

public sealed record SharedTicketDto(
    string Status,
    string TrainNumber,
    string TrainName,
    int CarriageNumber,
    int SeatNumber,
    string FromStation,
    string ToStation,
    DateTime Departure,
    string PassengerName);

public sealed record TicketShareLinkDto(string Url, DateTime ExpiresAt);

public sealed record ChangeTicketSeatRequest(Guid SeatId);
public sealed record TicketSeatChangeResult(
    TicketDetailsDto Ticket,
    Guid TripRunId,
    Guid SeatId,
    Guid PreviousSeatId,
    int PreviousCarriageNumber);

public sealed record SeatAlertDto(Guid Id, Guid TripRunId);

public sealed record NotificationDto(
    Guid Id,
    Guid UserId,
    string Type,
    string Title,
    string Body,
    Guid? TicketId,
    Guid? TripRunId,
    bool IsRead,
    DateTime CreatedAt);

/// <summary>Ticket information and cancellation eligibility shown on the confirmation screen.</summary>
public sealed record TicketCancellationPreviewDto(
    bool CanCancel,
    bool SeatReleased,
    string Warning,
    TicketDetailsDto Ticket);

/// <summary>Ticket details returned after a passenger cancellation.</summary>
public sealed record TicketCancellationDto(
    TicketDetailsDto Ticket,
    string CancellationReason,
    bool SeatReleased);

public sealed record TicketCancellationResult(
    TicketCancellationDto Cancellation,
    Guid TripRunId,
    Guid SeatId,
    int CarriageNumber,
    IReadOnlyList<NotificationDto> Notifications);
