using EgyptRailways.Application.DTOs.TicketDTOs;

namespace EgyptRailways.Application.DTOs.TravelDTOs;

public sealed record StationDto(
    Guid Id,
    string Code,
    string NameAr,
    string NameEn,
    string Region,
    bool HasService = true);

/// <summary>Represents a ticket window at a station.</summary>
public sealed record TicketWindowDto(Guid Id, int Number, bool IsActive);

public sealed record TripClassDto(string Class, int SeatsAvailable, decimal Price);

public sealed record TripDto(
    Guid TripRunId,
    string TrainNumber,
    string TrainName,
    DateTime Departure,
    DateTime Arrival,
    IReadOnlyList<TripClassDto> Classes,
    string Status,
    bool IsBookable);

public sealed record SeatDto(Guid SeatId, int Number, bool IsWindow, string State);
public sealed record CarriageDto(int CarriageNumber, string Class, int SeatCount);
public sealed record SeatHoldDto(Guid HoldId, Guid SeatId, int CarriageNumber, DateTime ExpiresAt);

public sealed record SavePassengerRequest(
    string FullName,
    string PassengerType,
    string? NationalId,
    string? PassportNumber,
    string? Nationality,
    string Relationship);

public sealed record SavedPassengerDto(
    Guid Id,
    string FullName,
    string PassengerType,
    string? NationalId,
    string? PassportNumber,
    string? Nationality,
    string Relationship);

public sealed record InlinePassengerRequest(
    string FullName,
    string PassengerType,
    string? NationalId,
    string? PassportNumber,
    string? Nationality,
    Guid? SavedPassengerId);

public sealed record CreateBookingRequest(
    Guid TripRunId,
    Guid FromStationId,
    Guid ToStationId,
    IReadOnlyList<Guid> SeatHoldIds,
    IReadOnlyList<InlinePassengerRequest> Passengers,
    bool TermsAccepted,
    string TermsVersion);

public sealed record TicketDto(
    Guid TicketId,
    Guid SeatId,
    string PassengerName,
    int CarriageNumber,
    int SeatNumber,
    string Status,
    string QrToken);

public sealed record BookingDto(
    string Reference,
    string Status,
    decimal TotalAmount,
    IReadOnlyList<TicketDto> Tickets,
    string Channel = "MobileApp");

public sealed record BookingTermsDto(
    int ArriveAtStationMinutesBefore,
    int ActivationCutoffMinutesBefore,
    decimal FinePercentOfTicket,
    string Version);

public sealed record HomeNextTripDto(
    Guid TripRunId,
    string TrainNumber,
    string TrainName,
    string FromStation,
    string ToStation,
    DateTime Departure,
    DateTime Arrival,
    int CarriageNumber,
    int SeatNumber,
    string BookingReference,
    string Status,
    DateTime StartsAt);

public sealed record FrequentTripDto(
    string FromStation,
    string ToStation,
    string? DepartureTime,
    IReadOnlyList<string> Days);

public sealed record HomeDto(
    HomeNextTripDto? NextTrip,
    IReadOnlyList<FrequentTripDto> FrequentTrips,
    decimal OutstandingFines,
    int UnreadNotificationsCount);

public sealed record QuickBookDto(Guid FromStationId, Guid ToStationId, DateOnly LastTravelDate);

public sealed record TripAvailabilityDto(DateOnly Date, bool HasTrips, decimal? LowestPrice);
public sealed record NextDepartureDto(string TrainNumber, DateTime DepartureTime, string Destination);
public sealed record ReturnSuggestionDto(Guid FromStationId, Guid ToStationId, Guid? SuggestedTripRunId, DateTime? Departure);

public sealed record TrackingStopDto(
    Guid StationId,
    string NameAr,
    string NameEn,
    DateTime? ScheduledArrival,
    DateTime? ScheduledDeparture,
    string State);

public sealed record TrackingDto(
    string Status,
    TrackingStopDto CurrentStop,
    TrackingStopDto? NextStop,
    int ProgressPercent,
    decimal? RemainingKm,
    DateTime ScheduledArrival,
    string? Platform,
    double? SpeedKmh,
    IReadOnlyList<TrackingStopDto> Stops);

public sealed record PlatformChangeResult(
    bool Changed,
    IReadOnlyList<NotificationDto> Notifications);
