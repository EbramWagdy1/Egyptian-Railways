import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/my_trips/data/tickets_repository.dart';
import 'package:egyptianrailways/features/my_trips/model/my_trip_model.dart';

enum TrackingStationStatus {
  passed,
  current,
  upcoming,
}

enum LocationShareMode {
  none,
  once,
  continuous,
}

class TrackableTrainModel {
  const TrackableTrainModel({
    required this.tripRunId,
    required this.trainNumber,
    required this.fromStation,
    required this.toStation,
    required this.bookingReference,
    required this.isActivated,
    this.departure,
    this.arrival,
  });

  final String tripRunId;
  final String trainNumber;
  final String fromStation;
  final String toStation;
  final String bookingReference;
  final bool isActivated;
  final DateTime? departure;
  final DateTime? arrival;

  bool get isCurrentlyInTripWindow {
    final now = DateTime.now();
    if (departure != null && arrival != null) {
      return now.isAfter(departure!.subtract(const Duration(minutes: 20))) &&
          now.isBefore(arrival!.add(const Duration(minutes: 30)));
    }
    if (departure != null) {
      return now.isAfter(departure!.subtract(const Duration(minutes: 20)));
    }
    return isActivated;
  }

  /// User is considered actually onboard if their ticket is activated
  /// and the trip is within the active travel window (or departure has passed).
  bool get isLikelyOnTrain => isActivated && isCurrentlyInTripWindow;

  String get routeLabel => '$fromStation ← $toStation';

  String get timeLabel {
    if (departure == null) return '';
    return TicketsRepository.formatHm(departure!);
  }

  factory TrackableTrainModel.fromBooking(BookingSummaryModel booking) {
    final hasActivatedTicket = booking.tickets.any(
      (t) =>
          TicketsRepository.mapTicketStatus(
            t.status.isNotEmpty ? t.status : booking.status,
          ) ==
          TripBookingStatus.activated,
    );
    final bookingActivated = TicketsRepository.mapTicketStatus(booking.status) ==
        TripBookingStatus.activated;

    return TrackableTrainModel(
      tripRunId: booking.tripRunId,
      trainNumber: booking.trainNumber,
      fromStation: booking.fromStation,
      toStation: booking.toStation,
      bookingReference: booking.reference,
      isActivated: hasActivatedTicket || bookingActivated,
      departure: booking.departure,
      arrival: booking.arrival,
    );
  }
}

class TrackingStationModel {
  const TrackingStationModel({
    required this.name,
    required this.timeLabel,
    required this.status,
    this.stationId,
    this.platform,
  });

  final String name;
  final String timeLabel;
  final TrackingStationStatus status;
  final String? stationId;
  final String? platform;

  factory TrackingStationModel.fromJson(Map<String, dynamic> json) {
    final nestedStation = json['station'] is Map
        ? Map<String, dynamic>.from(json['station'] as Map)
        : null;

    final rawName = _firstNonEmpty([
      json['nameAr'],
      json['stationNameAr'],
      json['arabicName'],
      json['stationName'],
      json['stopName'],
      json['name'],
      json['title'],
      json['nameEn'],
      nestedStation?['nameAr'],
      nestedStation?['stationName'],
      nestedStation?['name'],
      nestedStation?['nameEn'],
      if (json['station'] is String) json['station'],
    ]);
    final name = TicketDetailsModel.localizeStationName(rawName);

    final status = _parseStatus((json['status'] ?? '').toString(), json);
    final platform = _firstNonEmpty([
      json['platform'],
      json['platformNumber'],
      nestedStation?['platform'],
    ]);

    final explicitLabel = (json['timeLabel'] ?? '').toString().trim();
    String timeLabel = explicitLabel;
    if (timeLabel.isEmpty) {
      final rawTime = _firstNonEmpty([
        json['actualArrival'],
        json['estimatedArrival'],
        json['scheduledArrival'],
        json['arrivalTime'],
        json['departureTime'],
        json['scheduledDeparture'],
        json['scheduledTime'],
        json['expectedTime'],
        json['arrival'],
        json['departure'],
        json['time'],
      ]);
      final parsedDt = DateTime.tryParse(rawTime)?.toLocal();
      final hm = parsedDt != null
          ? TicketsRepository.formatHm(parsedDt)
          : rawTime;

      final parts = <String>[];
      if (hm.isNotEmpty) parts.add(hm);
      if (status == TrackingStationStatus.passed) {
        parts.add('غادر');
      } else if (platform.isNotEmpty) {
        parts.add('رصيف $platform');
      }
      timeLabel = parts.join(' · ');
    }

    return TrackingStationModel(
      name: name,
      timeLabel: timeLabel,
      status: status,
      stationId: (json['stationId'] ?? nestedStation?['id'] ?? json['id'])
          ?.toString(),
      platform: platform.isEmpty ? null : platform,
    );
  }

  static String _firstNonEmpty(List<dynamic> candidates) {
    for (final c in candidates) {
      if (c == null) continue;
      final s = c.toString().trim();
      if (s.isNotEmpty) return s;
    }
    return '';
  }

  static TrackingStationStatus _parseStatus(
    String raw,
    Map<String, dynamic> json,
  ) {
    if (json['isCurrent'] == true) return TrackingStationStatus.current;
    if (json['isPassed'] == true || json['passed'] == true) {
      return TrackingStationStatus.passed;
    }
    final lower = raw.trim().toLowerCase();
    if (lower == 'passed' || lower == 'departed' || lower == 'completed') {
      return TrackingStationStatus.passed;
    }
    if (lower == 'current' || lower == 'next' || lower == 'arriving') {
      return TrackingStationStatus.current;
    }
    return TrackingStationStatus.upcoming;
  }
}

class LiveTrackingModel {
  const LiveTrackingModel({
    required this.trainNumber,
    required this.isOnTime,
    required this.statusLabel,
    required this.nextStationName,
    required this.nextStationTime,
    required this.nextStationEta,
    required this.progress,
    required this.remainingDistanceLabel,
    required this.expectedArrivalTime,
    required this.currentSpeedLabel,
    required this.stations,
    this.tripRunId = '',
    this.isOnTrain = false,
  });

  final String tripRunId;
  final String trainNumber;
  final bool isOnTime;
  final String statusLabel;
  final String nextStationName;
  final String nextStationTime;
  final String nextStationEta;
  final double progress;
  final String remainingDistanceLabel;
  final String expectedArrivalTime;
  final String currentSpeedLabel;
  final List<TrackingStationModel> stations;
  final bool isOnTrain;

  factory LiveTrackingModel.fromJson(
    Map<String, dynamic> json, {
    String fallbackTripRunId = '',
    String fallbackTrainNumber = '',
  }) {
    final rawTrain = (json['trainNumber'] ?? fallbackTrainNumber).toString();
    final trainNumber = rawTrain
        .replaceFirst(RegExp(r'^DEMO-', caseSensitive: false), '')
        .trim();

    final delayMinutes = _toInt(json['delayMinutes'] ?? json['delay']);
    final rawStatus =
        (json['statusLabel'] ?? json['status'] ?? '').toString().trim();
    final isOnTime = json['isOnTime'] is bool
        ? json['isOnTime'] as bool
        : (delayMinutes == null || delayMinutes <= 5) &&
            !rawStatus.toLowerCase().contains('delay');

    final statusLabel = rawStatus.isNotEmpty &&
            !RegExp(r'^[a-zA-Z_]+$').hasMatch(rawStatus)
        ? rawStatus
        : isOnTime
            ? AppStrings.onTime
            : (delayMinutes != null && delayMinutes > 0
                ? 'متأخر $delayMinutes د'
                : 'متأخر');

    final nextMap = json['nextStation'] is Map
        ? Map<String, dynamic>.from(json['nextStation'] as Map)
        : null;

    final rawStations = json['stations'] ??
        json['stops'] ??
        json['route'] ??
        json['routeStations'];
    final stations = rawStations is List
        ? rawStations
            .whereType<Map>()
            .map(
              (e) => TrackingStationModel.fromJson(
                Map<String, dynamic>.from(e),
              ),
            )
            .toList()
        : const <TrackingStationModel>[];

    TrackingStationModel? inferredNextStation;
    for (final s in stations) {
      if (s.status == TrackingStationStatus.current) {
        inferredNextStation = s;
        break;
      }
    }
    inferredNextStation ??= stations
        .where((s) => s.status == TrackingStationStatus.upcoming)
        .firstOrNull;

    final rawNextName = TrackingStationModel._firstNonEmpty([
      nextMap?['nameAr'],
      nextMap?['stationNameAr'],
      nextMap?['stationName'],
      nextMap?['name'],
      nextMap?['nameEn'],
      json['nextStationNameAr'],
      json['nextStationName'],
      json['nextStopName'],
      if (json['nextStation'] is String) json['nextStation'],
      inferredNextStation?.name,
    ]);
    final nextStationName = TicketDetailsModel.localizeStationName(rawNextName);

    final rawNextTime = TrackingStationModel._firstNonEmpty([
      nextMap?['estimatedArrival'],
      nextMap?['scheduledArrival'],
      nextMap?['arrivalTime'],
      nextMap?['time'],
      json['nextStationArrival'],
      json['nextStationTime'],
    ]);
    final nextTimeDt = DateTime.tryParse(rawNextTime)?.toLocal();
    final nextStationTime = nextTimeDt != null
        ? TicketsRepository.formatHm(nextTimeDt)
        : (rawNextTime.isEmpty
            ? (inferredNextStation?.timeLabel.split(' · ').firstOrNull ??
                '--:--')
            : rawNextTime);

    final etaMins = _toInt(
      nextMap?['etaMinutes'] ??
          nextMap?['minutesAway'] ??
          json['nextStationEtaMinutes'] ??
          json['etaMinutes'] ??
          json['minutesToNextStation'],
    );
    final rawEta = TrackingStationModel._firstNonEmpty([
      nextMap?['etaLabel'],
      json['nextStationEta'],
    ]);
    final nextStationEta = rawEta.isNotEmpty
        ? rawEta
        : (etaMins != null ? 'بعد $etaMins دقيقة' : '');

    final rawProgress = _toDouble(
          json['progress'] ??
              json['progressPercent'] ??
              json['completionPercentage'],
        ) ??
        0.0;
    final progress =
        rawProgress > 1.0 ? (rawProgress / 100.0).clamp(0.0, 1.0) : rawProgress.clamp(0.0, 1.0);

    final remainingKm = _toDouble(
      json['remainingDistanceKm'] ?? json['remainingKm'],
    );
    final rawRemainingLabel =
        (json['remainingDistanceLabel'] ?? '').toString().trim();
    final remainingDistanceLabel = rawRemainingLabel.isNotEmpty
        ? rawRemainingLabel
        : (remainingKm != null ? '${remainingKm.round()} كم' : '--');

    final rawExpectedArrival = TrackingStationModel._firstNonEmpty([
      json['expectedArrivalTime'],
      json['expectedArrival'],
      json['estimatedArrival'],
      json['estimatedArrivalTime'],
      json['finalArrivalTime'],
      json['arrivalTime'],
      json['arrival'],
    ]);
    final expectedDt = DateTime.tryParse(rawExpectedArrival)?.toLocal();
    final expectedArrivalTime = expectedDt != null
        ? TicketsRepository.formatHm(expectedDt)
        : (rawExpectedArrival.isEmpty
            ? (stations.isNotEmpty
                ? (stations.last.timeLabel.split(' · ').firstOrNull ?? '--:--')
                : '--:--')
            : rawExpectedArrival);

    final speedKmh = _toDouble(
      json['currentSpeedKmh'] ??
          json['speedKmh'] ??
          json['currentSpeed'] ??
          json['speed'] ??
          json['velocityKmh'],
    );
    final rawSpeedLabel =
        (json['currentSpeedLabel'] ?? '').toString().trim();
    final currentSpeedLabel = rawSpeedLabel.isNotEmpty
        ? rawSpeedLabel
        : (speedKmh != null ? '${speedKmh.round()} كم/س' : '-- كم/س');

    final isOnTrain = json['isOnTrain'] == true ||
        json['canShareLocation'] == true ||
        json['isPassengerOnboard'] == true;

    return LiveTrackingModel(
      tripRunId: (json['tripRunId'] ?? fallbackTripRunId).toString(),
      trainNumber: trainNumber,
      isOnTime: isOnTime,
      statusLabel: statusLabel,
      nextStationName: nextStationName.isEmpty ? '--' : nextStationName,
      nextStationTime: nextStationTime,
      nextStationEta: nextStationEta,
      progress: progress,
      remainingDistanceLabel: remainingDistanceLabel,
      expectedArrivalTime: expectedArrivalTime,
      currentSpeedLabel: currentSpeedLabel,
      stations: stations,
      isOnTrain: isOnTrain,
    );
  }

  static int? _toInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString());
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
