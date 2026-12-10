import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';

enum SeatStatus {
  available,
  window,
  booked,
}

class SeatModel {
  const SeatModel({
    this.seatId = '',
    required this.number,
    required this.status,
  });

  final String seatId;
  final int number;
  final SeatStatus status;

  bool get isBooked => status == SeatStatus.booked;
  bool get isWindow => status == SeatStatus.window;

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    final stateRaw = (json['state'] ?? json['status'] ?? 'Available')
        .toString()
        .trim()
        .toLowerCase();
    final isWindow = json['isWindow'] == true;
    final SeatStatus status;
    if (stateRaw == 'available') {
      status = isWindow ? SeatStatus.window : SeatStatus.available;
    } else {
      status = SeatStatus.booked;
    }

    final number = json['number'] is int
        ? json['number'] as int
        : int.tryParse(json['number']?.toString() ?? '') ?? 0;

    return SeatModel(
      seatId: (json['seatId'] ?? json['id'] ?? '').toString(),
      number: number,
      status: status,
    );
  }
}

class CarriageModel {
  const CarriageModel({
    required this.carriageNumber,
    required this.seatClass,
    required this.seatCount,
  });

  final int carriageNumber;
  final String seatClass;
  final int seatCount;

  factory CarriageModel.fromJson(Map<String, dynamic> json) {
    final number = json['carriageNumber'] is int
        ? json['carriageNumber'] as int
        : int.tryParse(json['carriageNumber']?.toString() ?? '') ?? 1;
    final count = json['seatCount'] is int
        ? json['seatCount'] as int
        : int.tryParse(json['seatCount']?.toString() ?? '') ?? 0;
    return CarriageModel(
      carriageNumber: number,
      seatClass: (json['class'] ?? json['seatClass'] ?? '').toString(),
      seatCount: count,
    );
  }
}

class BookingTermsModel {
  const BookingTermsModel({
    this.arriveAtStationMinutesBefore = 60,
    this.activationCutoffMinutesBefore = 30,
    this.finePercentOfTicket = 12.5,
    this.version = '1',
  });

  final int arriveAtStationMinutesBefore;
  final int activationCutoffMinutesBefore;
  final double finePercentOfTicket;
  final String version;

  factory BookingTermsModel.fromJson(Map<String, dynamic> json) {
    final arrive = json['arriveAtStationMinutesBefore'] is int
        ? json['arriveAtStationMinutesBefore'] as int
        : int.tryParse(json['arriveAtStationMinutesBefore']?.toString() ?? '') ??
            60;
    final cutoff = json['activationCutoffMinutesBefore'] is int
        ? json['activationCutoffMinutesBefore'] as int
        : int.tryParse(
                json['activationCutoffMinutesBefore']?.toString() ?? '') ??
            30;
    final fine = json['finePercentOfTicket'] is num
        ? (json['finePercentOfTicket'] as num).toDouble()
        : double.tryParse(json['finePercentOfTicket']?.toString() ?? '') ??
            12.5;
    return BookingTermsModel(
      arriveAtStationMinutesBefore: arrive,
      activationCutoffMinutesBefore: cutoff,
      finePercentOfTicket: fine,
      version: (json['version'] ?? '1').toString(),
    );
  }
}

class BookingConfirmationResult {
  const BookingConfirmationResult({
    required this.reference,
    required this.status,
    required this.totalAmount,
    this.ticketId = '',
    this.passengerName = '',
    this.carriageNumber = 1,
    this.seatNumber = 1,
    this.qrToken = '',
  });

  final String reference;
  final String status;
  final double totalAmount;
  final String ticketId;
  final String passengerName;
  final int carriageNumber;
  final int seatNumber;
  final String qrToken;

  factory BookingConfirmationResult.fromJson(Map<String, dynamic> json) {
    final rawTickets = json['tickets'];
    Map<String, dynamic>? firstTicket;
    if (rawTickets is List && rawTickets.isNotEmpty && rawTickets.first is Map) {
      firstTicket = Map<String, dynamic>.from(rawTickets.first as Map);
    }

    final total = json['totalAmount'] is num
        ? (json['totalAmount'] as num).toDouble()
        : double.tryParse(json['totalAmount']?.toString() ?? '') ?? 0.0;

    return BookingConfirmationResult(
      reference: (json['reference'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      totalAmount: total,
      ticketId: (firstTicket?['ticketId'] ?? '').toString(),
      passengerName: (firstTicket?['passengerName'] ?? '').toString(),
      carriageNumber: firstTicket?['carriageNumber'] is int
          ? firstTicket!['carriageNumber'] as int
          : int.tryParse(firstTicket?['carriageNumber']?.toString() ?? '') ?? 1,
      seatNumber: firstTicket?['seatNumber'] is int
          ? firstTicket!['seatNumber'] as int
          : int.tryParse(firstTicket?['seatNumber']?.toString() ?? '') ?? 1,
      qrToken: (firstTicket?['qrToken'] ?? '').toString(),
    );
  }
}

class SeatSelectionArgs {
  const SeatSelectionArgs({
    required this.train,
    required this.fromStation,
    required this.toStation,
    required this.departureDate,
    this.fromStationId,
    this.toStationId,
    this.isRoundTrip = false,
    this.returnDate,
    this.isReturnLeg = false,
    this.outboundTicket,
  });

  final TrainResultModel train;
  final String fromStation;
  final String toStation;
  final DateTime departureDate;
  final String? fromStationId;
  final String? toStationId;
  final bool isRoundTrip;
  final DateTime? returnDate;
  final bool isReturnLeg;
  final TicketDetailsModel? outboundTicket;
}
