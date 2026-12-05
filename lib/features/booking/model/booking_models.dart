import 'package:egyptianrailways/core/utils/app_strings.dart';

class PassengerModel {
  const PassengerModel({
    this.id,
    required this.fullName,
    required this.nationalId,
    required this.ticketType,
    required this.relationship,
  });

  final String? id;
  final String fullName;
  final String nationalId;
  final String ticketType;
  final String relationship;

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      id: json['id']?.toString(),
      fullName: json['fullName']?.toString() ?? '',
      nationalId: json['nationalId']?.toString() ??
          json['passportNumber']?.toString() ??
          '',
      ticketType: json['passengerType']?.toString() ?? 'عادي',
      relationship: json['relationship']?.toString() ?? 'أسرة / صديق',
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'fullName': fullName,
      'passengerType': ticketType,
      'nationalId': nationalId.isEmpty ? null : nationalId,
      'passportNumber': null,
      'nationality': 'مصر',
      'relationship': relationship,
    };
  }
}

class TicketDetailsModel {
  const TicketDetailsModel({
    required this.trainNumber,
    required this.fromStation,
    required this.toStation,
    required this.dateLabel,
    required this.departureTime,
    required this.arrivalTime,
    required this.carNumber,
    required this.seatNumber,
    required this.platform,
    required this.passengerName,
    required this.bookingNumber,
    required this.bookingDateLabel,
    required this.activationDeadline,
    this.isActivated = false,
  });

  final String trainNumber;
  final String fromStation;
  final String toStation;
  final String dateLabel;
  final String departureTime;
  final String arrivalTime;
  final String carNumber;
  final String seatNumber;
  final String platform;
  final String passengerName;
  final String bookingNumber;
  final String bookingDateLabel;
  final String activationDeadline;
  final bool isActivated;

  String get statusLabel =>
      isActivated ? AppStrings.activated : AppStrings.pendingActivation;

  /// Computes a `HH:mm` time shifted by [deltaMinutes] (e.g. -60 or -30).
  static String computeTimeOffset(
    String hhmm,
    int deltaMinutes, {
    String fallback = '06:35',
  }) {
    final parts = hhmm.trim().split(':');
    if (parts.length != 2) return fallback;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return fallback;
    final total = (hour * 60 + minute + deltaMinutes) % (24 * 60);
    final normalized = total < 0 ? total + 24 * 60 : total;
    final h = (normalized ~/ 60).toString().padLeft(2, '0');
    final m = (normalized % 60).toString().padLeft(2, '0');
    return '$h:$m';
  }
}
