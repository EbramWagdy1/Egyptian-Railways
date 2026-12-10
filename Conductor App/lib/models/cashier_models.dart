import 'json_helpers.dart';

/// Outcome returned by `POST /api/cashier/scans`.
enum CashierScanOutcome {
  readyToActivate,
  fineDue,
  alreadyActivated,
  invalid,
}

/// Unified ticket + trip + passenger + fine / previous-activation model used
/// across Cashier screens 42, 43, 44, and 45.
class CashierTicketDetails {
  final String ticketId;
  final String bookingReference;
  final String status;
  final String origin;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final String travelDate;
  final String trainNumber;
  final String carriageNumber;
  final String seatNumber;
  final String className;
  final String passengerName;
  final String passengerDocument;
  final String passengerType;
  final double? fineAmount;
  final String fineCurrency;
  final String fineReason;
  final String activatedAt;
  final String activatedStation;
  final String activatedWindow;
  final String message;

  const CashierTicketDetails({
    required this.ticketId,
    this.bookingReference = '',
    this.status = '',
    this.origin = '',
    this.destination = '',
    this.departureTime = '',
    this.arrivalTime = '',
    this.travelDate = '',
    this.trainNumber = '',
    this.carriageNumber = '',
    this.seatNumber = '',
    this.className = '',
    this.passengerName = '',
    this.passengerDocument = '',
    this.passengerType = '',
    this.fineAmount,
    this.fineCurrency = 'جنيه',
    this.fineReason = '',
    this.activatedAt = '',
    this.activatedStation = '',
    this.activatedWindow = '',
    this.message = '',
  });

  bool get hasFine => (fineAmount != null && fineAmount! > 0) || fineReason.isNotEmpty;

  String get formattedFineAmount {
    final amount = fineAmount;
    if (amount == null) return '';
    final formatted = amount % 1 == 0 ? amount.toInt().toString() : amount.toStringAsFixed(2);
    return '$formatted $fineCurrency';
  }

  String get routeLabel {
    if (origin.isNotEmpty && destination.isNotEmpty) {
      return '$origin ← $destination';
    }
    return origin.isNotEmpty ? origin : destination;
  }

  String get carriageAndSeatLabel {
    if (carriageNumber.isNotEmpty && seatNumber.isNotEmpty) {
      return '$carriageNumber · $seatNumber';
    }
    if (seatNumber.isNotEmpty) return 'مقعد $seatNumber';
    if (carriageNumber.isNotEmpty) return 'عربة $carriageNumber';
    return '—';
  }

  String get localizedStatusLabel {
    final normalized = status.trim().toLowerCase();
    if (normalized.isEmpty) return 'بانتظار التفعيل';
    if (normalized.contains('already') || normalized == 'activated' || normalized == 'active') {
      return 'مفعّلة';
    }
    if (normalized.contains('fine')) {
      return 'عليها غرامة';
    }
    if (normalized.contains('cancel')) {
      return 'ملغاة';
    }
    if (normalized.contains('expire')) {
      return 'منتهية';
    }
    if (normalized.contains('pending') ||
        normalized.contains('issued') ||
        normalized.contains('confirm') ||
        normalized.contains('ready') ||
        normalized.contains('wait')) {
      return 'بانتظار التفعيل';
    }
    return status;
  }

  String get localizedPassengerType {
    final normalized = passengerType.trim().toLowerCase();
    if (normalized.isEmpty) return '—';
    if (normalized == 'egyptian' || normalized == 'local') return 'مصري';
    if (normalized == 'foreign' || normalized == 'foreigner') return 'أجنبي';
    return passengerType;
  }

  String get formattedDocument {
    if (passengerDocument.isEmpty) return '—';
    if (passengerDocument.contains('تنتهي')) return passengerDocument;
    final clean = passengerDocument.replaceAll('*', '').trim();
    if (clean.length == 4) {
      return 'تنتهي بـ $clean';
    }
    if (clean.length > 4 && RegExp(r'^[0-9]+$').hasMatch(clean)) {
      return 'تنتهي بـ ${clean.substring(clean.length - 4)}';
    }
    return passengerDocument;
  }

  /// Parses flexibly from any nested or flat JSON map (or envelope).
  factory CashierTicketDetails.fromJson(
    dynamic raw, {
    dynamic bookingFallback,
  }) {
    final root = raw;
    // Also inspect `ticket` sub-object first if present so ticket-specific keys
    // (like id/status) take precedence over outer booking wrapper keys.
    final ticketNode = deepFindContainer(root, ['ticket']) ?? root;
    final tripNode = deepFindContainer(root, ['trip', 'tripRun', 'journey']) ??
        deepFindContainer(bookingFallback, ['trip', 'tripRun', 'journey']);
    final passengerNode = deepFindContainer(root, ['passenger', 'traveler', 'customer']);
    final fineNode = deepFindContainer(root, ['fine', 'penalty']);
    final activationNode = deepFindContainer(
      root,
      ['previousActivation', 'activation', 'activatedInfo'],
    );

    String pick(List<String> keys, [List<dynamic> extraSources = const []]) {
      for (final source in [
        ...extraSources,
        ticketNode,
        root,
        bookingFallback,
      ]) {
        final v = toStr(deepFind(source, keys));
        if (v.isNotEmpty) return v;
      }
      return '';
    }

    final ticketId = pick(['ticketId', 'id']);
    final bookingReference = pick([
      'bookingReference',
      'reference',
      'pnr',
      'bookingRef',
      'reservationCode',
      'bookingCode',
    ]);
    final status = pick([
      'ticketStatus',
      'activationStatus',
      'scanStatus',
      'status',
      'state',
    ]);
    final origin = pick([
      'originStationName',
      'originStation',
      'fromStationName',
      'fromStation',
      'departureStationName',
      'departureStation',
      'origin',
    ], [tripNode]);
    final destination = pick([
      'destinationStationName',
      'destinationStation',
      'toStationName',
      'toStation',
      'arrivalStationName',
      'arrivalStation',
      'destination',
    ], [tripNode]);
    final departureTime = pick([
      'departureTime',
      'departureAt',
      'departsAt',
      'departure',
    ], [tripNode]);
    final arrivalTime = pick([
      'arrivalTime',
      'arrivalAt',
      'arrivesAt',
      'arrival',
    ], [tripNode]);
    final travelDate = pick([
      'travelDate',
      'departureDate',
      'tripDate',
      'date',
    ], [tripNode]);
    final trainNumber = pick([
      'trainNumber',
      'trainNo',
      'trainCode',
    ], [tripNode]);
    final carriageNumber = pick([
      'carriageNumber',
      'carriageNo',
      'coachNumber',
      'carriage',
    ]);
    final seatNumber = pick([
      'seatNumber',
      'seatLabel',
      'seatNo',
      'seat',
    ]);
    final className = pick([
      'className',
      'ticketClass',
      'classType',
      'serviceClass',
      'trainClass',
    ], [tripNode]);
    final passengerName = pick([
      'passengerName',
      'fullName',
      'customerName',
      'name',
    ], [passengerNode]);
    final passengerDocument = pick([
      'nationalIdLast4',
      'idLast4',
      'cardLast4',
      'nationalIdMasked',
      'maskedNationalId',
      'idNumberMasked',
      'documentMasked',
      'nationalId',
      'passportNumber',
      'documentNumber',
      'identityNumber',
    ], [passengerNode]);
    final passengerType = pick([
      'passengerType',
      'nationalityType',
      'citizenType',
      'nationality',
      'passengerCategory',
    ], [passengerNode]);

    final fineAmount = toDoubleOrNull(
      deepFind(fineNode ?? root, [
        'fineAmount',
        'penaltyAmount',
        'amountDue',
        'dueAmount',
        'fine',
        'amount',
      ]),
    );
    final fineCurrency = pick(['fineCurrency', 'currency'], [fineNode]);
    final fineReason = pick([
      'fineReason',
      'fineDescription',
      'fineDetails',
      'penaltyReason',
      'fineMessage',
      'reason',
      'detail',
    ], [fineNode]);

    final activatedAt = pick([
      'activatedAt',
      'previousActivationAt',
      'previousActivatedAt',
      'activationTime',
      'checkedInAt',
      'scannedAt',
      'usedAt',
    ], [activationNode]);
    final activatedStation = pick([
      'activatedAtStation',
      'activatedStationName',
      'activationStation',
      'activatedStation',
      'stationName',
    ], [activationNode]);
    final activatedWindow = pick([
      'activatedAtWindow',
      'activatedWindowNumber',
      'activatedWindow',
      'windowNumber',
      'windowName',
      'counterNumber',
      'counterName',
      'boothNumber',
      'deskNumber',
    ], [activationNode]);

    final message = pick(['message', 'statusMessage', 'detail', 'errorMessage']);

    return CashierTicketDetails(
      ticketId: ticketId,
      bookingReference: bookingReference,
      status: status,
      origin: origin,
      destination: destination,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      travelDate: travelDate,
      trainNumber: trainNumber,
      carriageNumber: carriageNumber,
      seatNumber: seatNumber,
      className: className,
      passengerName: passengerName,
      passengerDocument: passengerDocument,
      passengerType: passengerType,
      fineAmount: fineAmount,
      fineCurrency: fineCurrency.isEmpty ? 'جنيه' : fineCurrency,
      fineReason: fineReason,
      activatedAt: activatedAt,
      activatedStation: activatedStation,
      activatedWindow: activatedWindow,
      message: message,
    );
  }

  /// Fills any empty fields on this object using [fallback].
  CashierTicketDetails mergeWith(CashierTicketDetails? fallback) {
    if (fallback == null) return this;
    String pick(String primary, String secondary) =>
        primary.isNotEmpty ? primary : secondary;

    return CashierTicketDetails(
      ticketId: pick(ticketId, fallback.ticketId),
      bookingReference: pick(bookingReference, fallback.bookingReference),
      status: pick(status, fallback.status),
      origin: pick(origin, fallback.origin),
      destination: pick(destination, fallback.destination),
      departureTime: pick(departureTime, fallback.departureTime),
      arrivalTime: pick(arrivalTime, fallback.arrivalTime),
      travelDate: pick(travelDate, fallback.travelDate),
      trainNumber: pick(trainNumber, fallback.trainNumber),
      carriageNumber: pick(carriageNumber, fallback.carriageNumber),
      seatNumber: pick(seatNumber, fallback.seatNumber),
      className: pick(className, fallback.className),
      passengerName: pick(passengerName, fallback.passengerName),
      passengerDocument: pick(passengerDocument, fallback.passengerDocument),
      passengerType: pick(passengerType, fallback.passengerType),
      fineAmount: fineAmount ?? fallback.fineAmount,
      fineCurrency: pick(fineCurrency, fallback.fineCurrency),
      fineReason: pick(fineReason, fallback.fineReason),
      activatedAt: pick(activatedAt, fallback.activatedAt),
      activatedStation: pick(activatedStation, fallback.activatedStation),
      activatedWindow: pick(activatedWindow, fallback.activatedWindow),
      message: pick(message, fallback.message),
    );
  }
}

class CashierScanResponse {
  final CashierScanOutcome outcome;
  final CashierTicketDetails ticket;
  final String message;

  const CashierScanResponse({
    required this.outcome,
    required this.ticket,
    required this.message,
  });
}

class CashierActivationResult {
  final CashierTicketDetails ticket;
  final bool fineCollected;
  final String message;

  const CashierActivationResult({
    required this.ticket,
    this.fineCollected = false,
    this.message = '',
  });
}

class CashierRecentOperation {
  final String passengerName;
  final String trainNumber;
  final String carriageNumber;
  final String seatNumber;
  final String time;
  final String status;

  const CashierRecentOperation({
    required this.passengerName,
    this.trainNumber = '',
    this.carriageNumber = '',
    this.seatNumber = '',
    this.time = '',
    this.status = '',
  });

  factory CashierRecentOperation.fromJson(Map<String, dynamic> json) {
    return CashierRecentOperation(
      passengerName: toStr(deepFind(json, ['passengerName', 'fullName', 'name'])),
      trainNumber: toStr(deepFind(json, ['trainNumber', 'trainNo'])),
      carriageNumber: toStr(deepFind(json, ['carriageNumber', 'carriageNo', 'carriage'])),
      seatNumber: toStr(deepFind(json, ['seatNumber', 'seatLabel', 'seat'])),
      time: toStr(deepFind(json, ['activatedAt', 'time', 'createdAt', 'timestamp'])),
      status: toStr(deepFind(json, ['status', 'action', 'type'])),
    );
  }
}

class CashierDashboard {
  final String stationName;
  final String windowLabel;
  final String shiftId;
  final int activatedToday;
  final int pendingToday;
  final List<CashierRecentOperation> recentOperations;

  const CashierDashboard({
    this.stationName = '',
    this.windowLabel = '',
    this.shiftId = '',
    this.activatedToday = 0,
    this.pendingToday = 0,
    this.recentOperations = const [],
  });

  factory CashierDashboard.fromJson(Map<String, dynamic> json) {
    final opsRaw = deepFindContainer(json, [
      'recentActivations',
      'recentOperations',
      'recentTransactions',
      'transactions',
      'activations',
      'items',
    ]);
    final ops = <CashierRecentOperation>[];
    if (opsRaw is List) {
      for (final item in opsRaw) {
        if (item is Map<String, dynamic>) {
          ops.add(CashierRecentOperation.fromJson(item));
        }
      }
    }

    return CashierDashboard(
      stationName: toStr(deepFind(json, ['stationName', 'station'])),
      windowLabel: toStr(deepFind(json, [
        'windowName',
        'windowNumber',
        'counterName',
        'counterNumber',
        'boothNumber',
      ])),
      shiftId: toStr(deepFind(json, ['shiftId', 'currentShiftId'])),
      activatedToday: toInt(deepFind(json, [
        'activatedToday',
        'activatedCount',
        'activatedTicketsCount',
        'completedCount',
      ])),
      pendingToday: toInt(deepFind(json, [
        'pendingToday',
        'pendingCount',
        'waitingCount',
        'pendingActivationCount',
        'unactivatedCount',
      ])),
      recentOperations: ops,
    );
  }
}
