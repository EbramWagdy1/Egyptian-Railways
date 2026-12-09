import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';

enum MyTripsTab {
  upcoming,
  past,
  cancelled;

  String get label {
    switch (this) {
      case MyTripsTab.upcoming:
        return AppStrings.tripsUpcoming;
      case MyTripsTab.past:
        return AppStrings.tripsPast;
      case MyTripsTab.cancelled:
        return AppStrings.tripsCancelled;
    }
  }
}

enum TripBookingStatus {
  pendingActivation,
  activated,
  completed,
  autoCancelled,
  cancelled,
}

class MyTripModel {
  const MyTripModel({
    required this.id,
    this.ticketId = '',
    this.bookingReference = '',
    this.tripRunId = '',
    required this.fromStation,
    required this.toStation,
    required this.trainNumber,
    required this.dateLabel,
    required this.carNumber,
    required this.seatNumber,
    required this.status,
    this.departureTime,
    this.arrivalTime,
    this.departureDateTime,
    this.arrivalDateTime,
    this.passengerName,
    this.rating,
    this.cancellationReason,
  });

  final String id;
  final String ticketId;
  final String bookingReference;
  final String tripRunId;
  final String fromStation;
  final String toStation;
  final String trainNumber;
  final String dateLabel;
  final String? departureTime;
  final String? arrivalTime;
  final DateTime? departureDateTime;
  final DateTime? arrivalDateTime;
  final String? passengerName;
  final String carNumber;
  final String seatNumber;
  final TripBookingStatus status;
  final int? rating;
  final String? cancellationReason;

  MyTripModel copyWith({
    int? rating,
  }) {
    return MyTripModel(
      id: id,
      ticketId: ticketId,
      bookingReference: bookingReference,
      tripRunId: tripRunId,
      fromStation: fromStation,
      toStation: toStation,
      trainNumber: trainNumber,
      dateLabel: dateLabel,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      departureDateTime: departureDateTime,
      arrivalDateTime: arrivalDateTime,
      passengerName: passengerName,
      carNumber: carNumber,
      seatNumber: seatNumber,
      status: status,
      rating: rating ?? this.rating,
      cancellationReason: cancellationReason,
    );
  }
}

class ReturnTripSuggestionModel {
  const ReturnTripSuggestionModel({
    required this.fromStation,
    required this.toStation,
    required this.dateLabel,
    required this.suggestedDate,
    this.fromStationId,
    this.toStationId,
  });

  final String fromStation;
  final String toStation;
  final String dateLabel;
  final DateTime suggestedDate;
  final String? fromStationId;
  final String? toStationId;
}

class BookingSummaryModel {
  const BookingSummaryModel({
    required this.reference,
    required this.status,
    required this.tripRunId,
    required this.trainNumber,
    required this.trainName,
    required this.fromStation,
    required this.toStation,
    this.departure,
    this.arrival,
    this.tickets = const [],
    this.returnFromStationId,
    this.returnToStationId,
    this.returnSuggestedDeparture,
  });

  final String reference;
  final String status;
  final String tripRunId;
  final String trainNumber;
  final String trainName;
  final String fromStation;
  final String toStation;
  final DateTime? departure;
  final DateTime? arrival;
  final List<BookingTicketSummaryItem> tickets;
  final String? returnFromStationId;
  final String? returnToStationId;
  final DateTime? returnSuggestedDeparture;

  factory BookingSummaryModel.fromJson(Map<String, dynamic> json) {
    final rawTickets = json['tickets'];
    final tickets = rawTickets is List
        ? rawTickets
            .whereType<Map>()
            .map(
              (e) => BookingTicketSummaryItem.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList()
        : const <BookingTicketSummaryItem>[];

    final rawSuggestion = json['returnSuggestion'];
    final suggestionMap = rawSuggestion is Map
        ? Map<String, dynamic>.from(rawSuggestion)
        : null;

    final rawTrain = (json['trainNumber'] ?? '').toString();
    final trainNumber =
        rawTrain.replaceFirst(RegExp(r'^DEMO-', caseSensitive: false), '').trim();

    return BookingSummaryModel(
      reference: (json['reference'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      tripRunId: (json['tripRunId'] ?? '').toString(),
      trainNumber: trainNumber,
      trainName: (json['trainName'] ?? '').toString(),
      fromStation:
          TicketDetailsModel.localizeStationName((json['fromStation'] ?? '').toString()),
      toStation:
          TicketDetailsModel.localizeStationName((json['toStation'] ?? '').toString()),
      departure:
          DateTime.tryParse((json['departure'] ?? '').toString())?.toLocal(),
      arrival:
          DateTime.tryParse((json['arrival'] ?? '').toString())?.toLocal(),
      tickets: tickets,
      returnFromStationId: suggestionMap?['fromStationId']?.toString(),
      returnToStationId: suggestionMap?['toStationId']?.toString(),
      returnSuggestedDeparture: suggestionMap?['departure'] != null
          ? DateTime.tryParse(suggestionMap!['departure'].toString())?.toLocal()
          : null,
    );
  }
}

class BookingTicketSummaryItem {
  const BookingTicketSummaryItem({
    required this.ticketId,
    required this.status,
    required this.carriageNumber,
    required this.seatNumber,
  });

  final String ticketId;
  final String status;
  final int carriageNumber;
  final int seatNumber;

  factory BookingTicketSummaryItem.fromJson(Map<String, dynamic> json) {
    return BookingTicketSummaryItem(
      ticketId: (json['ticketId'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      carriageNumber: json['carriageNumber'] is int
          ? json['carriageNumber'] as int
          : int.tryParse(json['carriageNumber']?.toString() ?? '') ?? 1,
      seatNumber: json['seatNumber'] is int
          ? json['seatNumber'] as int
          : int.tryParse(json['seatNumber']?.toString() ?? '') ?? 1,
    );
  }
}

class FineModel {
  const FineModel({
    required this.fineId,
    required this.amount,
    required this.ticketId,
    this.tripDate,
    this.reason,
  });

  final String fineId;
  final double amount;
  final String ticketId;
  final DateTime? tripDate;
  final String? reason;

  factory FineModel.fromJson(Map<String, dynamic> json) {
    return FineModel(
      fineId: (json['fineId'] ?? '').toString(),
      amount: json['amount'] is num
          ? (json['amount'] as num).toDouble()
          : double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      ticketId: (json['ticketId'] ?? '').toString(),
      tripDate: DateTime.tryParse((json['tripDate'] ?? '').toString())?.toLocal(),
      reason: json['reason']?.toString(),
    );
  }
}

class TicketCancelPreviewModel {
  const TicketCancelPreviewModel({
    required this.canCancel,
    required this.seatReleased,
    this.warning,
    this.ticket,
  });

  final bool canCancel;
  final bool seatReleased;
  final String? warning;
  final TicketDetailsModel? ticket;

  factory TicketCancelPreviewModel.fromJson(Map<String, dynamic> json) {
    final rawTicket = json['ticket'];
    return TicketCancelPreviewModel(
      canCancel: json['canCancel'] != false,
      seatReleased: json['seatReleased'] == true,
      warning: json['warning']?.toString(),
      ticket: rawTicket is Map
          ? TicketDetailsModel.fromTicketDetailsDto(
              Map<String, dynamic>.from(rawTicket),
            )
          : null,
    );
  }
}

class TicketCancellationResultModel {
  const TicketCancellationResultModel({
    this.ticket,
    this.cancellationReason,
    this.seatReleased = true,
  });

  final TicketDetailsModel? ticket;
  final String? cancellationReason;
  final bool seatReleased;

  factory TicketCancellationResultModel.fromJson(Map<String, dynamic> json) {
    final rawTicket = json['ticket'];
    return TicketCancellationResultModel(
      ticket: rawTicket is Map
          ? TicketDetailsModel.fromTicketDetailsDto(
              Map<String, dynamic>.from(rawTicket),
            )
          : null,
      cancellationReason: json['cancellationReason']?.toString(),
      seatReleased: json['seatReleased'] != false,
    );
  }
}
