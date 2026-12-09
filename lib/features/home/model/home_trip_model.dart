import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';

class BookedTripModel {
  const BookedTripModel({
    required this.trainNumber,
    required this.statusLabel,
    required this.departureTime,
    required this.arrivalTime,
    required this.fromStation,
    required this.platform,
    required this.toStation,
    required this.carNumber,
    required this.seatNumber,
    required this.startsIn,
    this.ticketId,
    this.bookingReference,
  });

  final String trainNumber;
  final String statusLabel;
  final String departureTime;
  final String arrivalTime;
  final String fromStation;
  final String platform;
  final String toStation;
  final String carNumber;
  final String seatNumber;
  final String startsIn;
  final String? ticketId;
  final String? bookingReference;

  static String _formatHm(DateTime? dt, String fallback) {
    if (dt == null) return fallback;
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _localizeStatus(String raw) {
    final lower = raw.trim().toLowerCase().replaceAll('_', '');
    if (lower.contains('pending') ||
        lower.contains('unactivat') ||
        lower.contains('awaiting')) {
      return AppStrings.pendingActivation;
    }
    if (lower == 'activated' || lower == 'active') {
      return AppStrings.activated;
    }
    if (lower == 'scheduled' || lower == 'ontime' || lower == 'upcoming') {
      return AppStrings.onTime;
    }
    if (lower == 'inprogress') return AppStrings.trainInProgress;
    if (lower == 'confirmed') return AppStrings.bookingConfirmedStatus;
    if (lower == 'completed') return AppStrings.completed;
    if (lower == 'autocancelled') return AppStrings.autoCancelled;
    if (lower.contains('delay')) return AppStrings.trainDelayed;
    if (lower.contains('cancel')) return AppStrings.tripsCancelled;
    return raw.isEmpty ? AppStrings.pendingActivation : raw;
  }

  factory BookedTripModel.fromJson(Map<String, dynamic> json) {
    final rawTrain =
        (json['trainNumber'] ?? json['trainNo'] ?? '').toString();
    final trainNumber = rawTrain
        .replaceFirst(RegExp(r'^DEMO-', caseSensitive: false), '')
        .trim();

    final depDt =
        DateTime.tryParse((json['departure'] ?? '').toString())?.toLocal();
    final arrDt =
        DateTime.tryParse((json['arrival'] ?? '').toString())?.toLocal();
    final startsDt =
        DateTime.tryParse((json['startsAt'] ?? json['departure'] ?? '').toString())
            ?.toLocal();

    final statusRaw =
        (json['statusLabel'] ?? json['status'] ?? AppStrings.onTime).toString();
    final startsInRaw =
        (json['startsIn'] ?? json['remainingTime'] ?? '').toString();

    return BookedTripModel(
      trainNumber: trainNumber,
      statusLabel: _localizeStatus(statusRaw),
      departureTime: _formatHm(
        depDt,
        (json['departureTime'] ?? json['departTime'] ?? '').toString(),
      ),
      arrivalTime: _formatHm(
        arrDt,
        (json['arrivalTime'] ?? json['arriveTime'] ?? '').toString(),
      ),
      fromStation: AppL10n.localizeStation(
        (json['fromStation'] ?? json['fromStationName'] ?? '').toString(),
      ),
      platform: (json['platform'] ?? json['platformNumber'] ?? '-').toString(),
      toStation: AppL10n.localizeStation(
        (json['toStation'] ?? json['toStationName'] ?? '').toString(),
      ),
      carNumber:
          (json['carNumber'] ?? json['carriageNumber'] ?? '-').toString(),
      seatNumber: (json['seatNumber'] ?? json['seatNo'] ?? '-').toString(),
      startsIn: startsInRaw.isNotEmpty
          ? startsInRaw
          : AppL10n.formatStartsIn(startsDt),
      ticketId: json['ticketId']?.toString(),
      bookingReference:
          (json['bookingReference'] ?? json['reference'])?.toString(),
    );
  }
}

class SelectDateArgs {
  const SelectDateArgs({
    required this.fromStation,
    required this.toStation,
    required this.isRoundTrip,
    this.initialDeparture,
    this.initialReturn,
  });

  final String fromStation;
  final String toStation;
  final bool isRoundTrip;
  final DateTime? initialDeparture;
  final DateTime? initialReturn;
}

class SelectedDateResult {
  const SelectedDateResult({
    required this.departureDate,
    this.returnDate,
  });

  final DateTime departureDate;
  final DateTime? returnDate;
}

class FrequentRouteModel {
  const FrequentRouteModel({
    required this.fromStation,
    required this.toStation,
    required this.schedule,
    this.fromStationId,
    this.toStationId,
  });

  final String fromStation;
  final String toStation;
  final String schedule;
  final String? fromStationId;
  final String? toStationId;

  factory FrequentRouteModel.fromJson(Map<String, dynamic> json) {
    final explicitSchedule = (json['schedule'] ??
            json['usualSchedule'] ??
            json['tripCountLabel'] ??
            '')
        .toString();
    String schedule = explicitSchedule;
    if (schedule.isEmpty) {
      final rawDays = json['days'];
      final depTime = (json['departureTime'] ?? '').toString();
      final dayLabel = (rawDays is List && rawDays.isNotEmpty)
          ? AppL10n.localizeRecurringDay(rawDays.first.toString())
          : '';
      schedule = [dayLabel, depTime].where((s) => s.isNotEmpty).join(' · ');
    }

    return FrequentRouteModel(
      fromStation: AppL10n.localizeStation(
        (json['fromStation'] ?? json['fromStationName'] ?? '').toString(),
      ),
      toStation: AppL10n.localizeStation(
        (json['toStation'] ?? json['toStationName'] ?? '').toString(),
      ),
      schedule: schedule,
      fromStationId: json['fromStationId']?.toString(),
      toStationId: json['toStationId']?.toString(),
    );
  }
}

class QuickBookModel {
  const QuickBookModel({
    required this.fromStation,
    required this.toStation,
    this.fromStationId,
    this.toStationId,
    this.departureDate,
    this.isRoundTrip = false,
  });

  final String fromStation;
  final String toStation;
  final String? fromStationId;
  final String? toStationId;
  final DateTime? departureDate;
  final bool isRoundTrip;

  factory QuickBookModel.fromJson(Map<String, dynamic> json) {
    final rawDate = json['departureDate']?.toString();
    return QuickBookModel(
      fromStation:
          (json['fromStation'] ?? json['fromStationName'] ?? '').toString(),
      toStation:
          (json['toStation'] ?? json['toStationName'] ?? '').toString(),
      fromStationId: json['fromStationId']?.toString(),
      toStationId: json['toStationId']?.toString(),
      departureDate: rawDate != null ? DateTime.tryParse(rawDate) : null,
      isRoundTrip: json['isRoundTrip'] == true,
    );
  }
}

class HomeDashboardModel {
  const HomeDashboardModel({
    this.userName,
    this.bookedTrip,
    this.frequentRoutes = const [],
  });

  final String? userName;
  final BookedTripModel? bookedTrip;
  final List<FrequentRouteModel> frequentRoutes;

  factory HomeDashboardModel.fromJson(Map<String, dynamic> json) {
    final rawNextTrip = json['nextTrip'] ?? json['upcomingTrip'] ?? json['bookedTrip'];
    final BookedTripModel? parsedTrip = rawNextTrip is Map
        ? BookedTripModel.fromJson(Map<String, dynamic>.from(rawNextTrip))
        : null;

    final rawRoutes = json['frequentTrips'] ?? json['frequentRoutes'];
    final List<FrequentRouteModel> parsedRoutes = rawRoutes is List
        ? rawRoutes
            .whereType<Map>()
            .map((e) => FrequentRouteModel.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const [];

    return HomeDashboardModel(
      userName: (json['userName'] ?? json['fullName'])?.toString(),
      bookedTrip: parsedTrip,
      frequentRoutes: parsedRoutes,
    );
  }
}
