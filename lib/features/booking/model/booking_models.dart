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

  static String _localizePassengerType(String? raw) {
    final lower = (raw ?? '').trim().toLowerCase();
    if (lower == 'foreigner') return 'أجنبي';
    if (lower == 'egyptian') return 'عادي';
    return (raw == null || raw.trim().isEmpty) ? 'عادي' : raw.trim();
  }

  static String _localizeRelationship(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'self':
        return 'نفسي';
      case 'family':
        return 'أسرة';
      case 'friend':
        return 'صديق';
      case 'other':
        return 'أخرى';
      default:
        return (raw == null || raw.trim().isEmpty)
            ? 'أسرة / صديق'
            : raw.trim();
    }
  }

  static String _apiPassengerType(String raw) {
    final lower = raw.trim().toLowerCase();
    if (lower.contains('أجنبي') || lower.contains('foreign')) {
      return 'Foreigner';
    }
    return 'Egyptian';
  }

  static String _apiRelationship(String raw) {
    final trimmed = raw.trim();
    final lower = trimmed.toLowerCase();
    if (trimmed.contains('نفس') || lower == 'self') return 'Self';
    if (trimmed.contains('أسرة') ||
        trimmed.contains('أب') ||
        trimmed.contains('أخ') ||
        trimmed.contains('زوج') ||
        trimmed.contains('ابن') ||
        lower == 'family') {
      return 'Family';
    }
    if (trimmed.contains('صديق') || lower == 'friend') return 'Friend';
    return 'Other';
  }

  factory PassengerModel.fromJson(Map<String, dynamic> json) {
    return PassengerModel(
      id: json['id']?.toString(),
      fullName: json['fullName']?.toString() ?? '',
      nationalId:
          json['nationalId']?.toString() ??
          json['passportNumber']?.toString() ??
          '',
      ticketType: _localizePassengerType(json['passengerType']?.toString()),
      relationship: _localizeRelationship(json['relationship']?.toString()),
    );
  }

  Map<String, dynamic> toApiJson() {
    return {
      'fullName': fullName,
      'passengerType': _apiPassengerType(ticketType),
      'nationalId': nationalId.isEmpty ? null : nationalId,
      'passportNumber': null,
      'nationality': 'مصر',
      'relationship': _apiRelationship(relationship),
    };
  }
}

class TicketDetailsModel {
  const TicketDetailsModel({
    this.ticketId = '',
    this.qrToken = '',
    this.rawStatus = '',
    this.cancellationReason,
    this.seatReleased = false,
    this.fineAmount,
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

  final String ticketId;
  final String qrToken;
  final String rawStatus;
  final String? cancellationReason;
  final bool seatReleased;
  final double? fineAmount;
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

  String get storageKey => ticketId.isNotEmpty
      ? ticketId
      : '${bookingNumber}_${carNumber}_$seatNumber';

  TicketDetailsModel copyWith({
    String? ticketId,
    String? qrToken,
    String? rawStatus,
    String? cancellationReason,
    bool? seatReleased,
    double? fineAmount,
    String? trainNumber,
    String? fromStation,
    String? toStation,
    String? dateLabel,
    String? departureTime,
    String? arrivalTime,
    String? carNumber,
    String? seatNumber,
    String? platform,
    String? passengerName,
    String? bookingNumber,
    String? bookingDateLabel,
    String? activationDeadline,
    bool? isActivated,
  }) {
    return TicketDetailsModel(
      ticketId: ticketId ?? this.ticketId,
      qrToken: qrToken ?? this.qrToken,
      rawStatus: rawStatus ?? this.rawStatus,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      seatReleased: seatReleased ?? this.seatReleased,
      fineAmount: fineAmount ?? this.fineAmount,
      trainNumber: trainNumber ?? this.trainNumber,
      fromStation: fromStation ?? this.fromStation,
      toStation: toStation ?? this.toStation,
      dateLabel: dateLabel ?? this.dateLabel,
      departureTime: departureTime ?? this.departureTime,
      arrivalTime: arrivalTime ?? this.arrivalTime,
      carNumber: carNumber ?? this.carNumber,
      seatNumber: seatNumber ?? this.seatNumber,
      platform: platform ?? this.platform,
      passengerName: passengerName ?? this.passengerName,
      bookingNumber: bookingNumber ?? this.bookingNumber,
      bookingDateLabel: bookingDateLabel ?? this.bookingDateLabel,
      activationDeadline: activationDeadline ?? this.activationDeadline,
      isActivated: isActivated ?? this.isActivated,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ticketId': ticketId,
      'qrToken': qrToken,
      'rawStatus': rawStatus,
      'cancellationReason': cancellationReason,
      'seatReleased': seatReleased,
      'fineAmount': fineAmount,
      'trainNumber': trainNumber,
      'fromStation': fromStation,
      'toStation': toStation,
      'dateLabel': dateLabel,
      'departureTime': departureTime,
      'arrivalTime': arrivalTime,
      'carNumber': carNumber,
      'seatNumber': seatNumber,
      'platform': platform,
      'passengerName': passengerName,
      'bookingNumber': bookingNumber,
      'bookingDateLabel': bookingDateLabel,
      'activationDeadline': activationDeadline,
      'isActivated': isActivated,
    };
  }

  factory TicketDetailsModel.fromJson(Map<String, dynamic> json) {
    return TicketDetailsModel(
      ticketId: (json['ticketId'] ?? '').toString(),
      qrToken: (json['qrToken'] ?? '').toString(),
      rawStatus: (json['rawStatus'] ?? '').toString(),
      cancellationReason: json['cancellationReason']?.toString(),
      seatReleased: json['seatReleased'] == true,
      fineAmount: json['fineAmount'] is num
          ? (json['fineAmount'] as num).toDouble()
          : double.tryParse(json['fineAmount']?.toString() ?? ''),
      trainNumber: (json['trainNumber'] ?? '').toString(),
      fromStation: (json['fromStation'] ?? '').toString(),
      toStation: (json['toStation'] ?? '').toString(),
      dateLabel: (json['dateLabel'] ?? '').toString(),
      departureTime: (json['departureTime'] ?? '').toString(),
      arrivalTime: (json['arrivalTime'] ?? '').toString(),
      carNumber: (json['carNumber'] ?? '').toString(),
      seatNumber: (json['seatNumber'] ?? '').toString(),
      platform: (json['platform'] ?? '3').toString(),
      passengerName: (json['passengerName'] ?? '').toString(),
      bookingNumber: (json['bookingNumber'] ?? '').toString(),
      bookingDateLabel: (json['bookingDateLabel'] ?? '').toString(),
      activationDeadline: (json['activationDeadline'] ?? '').toString(),
      isActivated: json['isActivated'] == true,
    );
  }

  factory TicketDetailsModel.fromTicketDetailsDto(
    Map<String, dynamic> json, {
    String? fallbackArrivalTime,
    String? fallbackPlatform,
  }) {
    final depDt = DateTime.tryParse((json['departure'] ?? '').toString())
        ?.toLocal();
    final cutoffDt = DateTime.tryParse(
      (json['activationCutoff'] ?? '').toString(),
    )?.toLocal();
    final rawTrain = (json['trainNumber'] ?? '').toString();
    final trainNumber = rawTrain
        .replaceFirst(RegExp(r'^DEMO-', caseSensitive: false), '')
        .trim();
    final rawStatus = (json['status'] ?? '').toString();
    final lowerStatus = rawStatus.trim().toLowerCase();
    final isActivated =
        lowerStatus == 'activated' ||
        lowerStatus == 'checked' ||
        lowerStatus == 'completed';

    final depHm = depDt != null ? _formatHm(depDt) : '--:--';
    final arrHm =
        (fallbackArrivalTime != null && fallbackArrivalTime.isNotEmpty)
        ? fallbackArrivalTime
        : depHm;
    final cutoffHm = cutoffDt != null
        ? _formatHm(cutoffDt)
        : computeTimeOffset(depHm, -30, fallback: depHm);

    final dateStr = depDt != null ? _formatArabicDate(depDt) : '';
    final now = DateTime.now();
    final bookingDateStr =
        '${now.day} ${_arabicMonths[now.month - 1]} ${now.year}';

    return TicketDetailsModel(
      ticketId: (json['ticketId'] ?? '').toString(),
      qrToken: (json['qrToken'] ?? '').toString(),
      rawStatus: rawStatus,
      trainNumber: trainNumber,
      fromStation: localizeStationName((json['fromStation'] ?? '').toString()),
      toStation: localizeStationName((json['toStation'] ?? '').toString()),
      dateLabel: dateStr,
      departureTime: depHm,
      arrivalTime: arrHm,
      carNumber: (json['carriageNumber'] ?? '-').toString(),
      seatNumber: (json['seatNumber'] ?? '-').toString(),
      platform: (fallbackPlatform != null && fallbackPlatform.isNotEmpty)
          ? fallbackPlatform
          : '3',
      passengerName: (json['passengerName'] ?? '').toString(),
      bookingNumber: (json['bookingReference'] ?? '').toString(),
      bookingDateLabel: bookingDateStr,
      activationDeadline: cutoffHm,
      isActivated: isActivated,
    );
  }

  factory TicketDetailsModel.fromBookingConfirmation({
    required String ticketId,
    required String qrToken,
    required String rawStatus,
    required String trainNumber,
    required String fromStation,
    required String toStation,
    required DateTime departureDate,
    required String departureTime,
    required String arrivalTime,
    required int carriageNumber,
    required int seatNumber,
    required String passengerName,
    required String bookingReference,
  }) {
    final depTime = departureTime.isEmpty ? '07:05' : departureTime;
    final arrTime = arrivalTime.isEmpty ? '13:05' : arrivalTime;
    final now = DateTime.now();

    return TicketDetailsModel(
      ticketId: ticketId,
      qrToken: qrToken,
      rawStatus: rawStatus,
      trainNumber: trainNumber,
      fromStation: fromStation,
      toStation: toStation,
      dateLabel: _formatArabicDate(departureDate),
      departureTime: depTime,
      arrivalTime: arrTime,
      carNumber: '$carriageNumber',
      seatNumber: '$seatNumber',
      platform: '3',
      passengerName: passengerName,
      bookingNumber: bookingReference.isNotEmpty
          ? bookingReference
          : 'ENR-BOOKED',
      bookingDateLabel:
          '${now.day} ${_arabicMonths[now.month - 1]} ${now.year}',
      activationDeadline: computeTimeOffset(depTime, -30, fallback: '06:35'),
    );
  }

  static const List<String> _arabicWeekdays = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _arabicMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String _formatHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String _formatArabicDate(DateTime dt) {
    final weekday = _arabicWeekdays[dt.weekday - 1];
    final month = _arabicMonths[dt.month - 1];
    return '$weekday ${dt.day} $month';
  }

  static String localizeStationName(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return s;
    const map = <String, String>{
      'cairo station': 'القاهرة',
      'upper egypt railway station': 'بشتيل',
      'alexandria station': 'الأسكندرية',
      'sidi gaber railway station': 'سيدي جابر',
      'assiut station': 'أسيوط',
      'aswan station': 'أسوان',
      'luxor station': 'الأقصر',
      'sohag station': 'سوهاج',
      'minya station': 'المنيا',
      'qena station': 'قنا',
      'beni suef station': 'بني سويف',
      'fayoum station': 'الفيوم',
      'tanta station': 'طنطا',
      'banha station': 'بنها',
      'mansoura station': 'المنصورة',
      'zagazig station': 'الزقازيق',
      'ismailia station': 'الإسماعيلية',
      'port said station': 'بورسعيد',
      'suez station': 'السويس',
      'damanhour station': 'دمنهور',
      'shebin el-kom station': 'شبين الكوم',
      'marsa matrouh station': 'مرسى مطروح',
    };
    return map[s.toLowerCase()] ?? s;
  }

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

class BookingConfirmedArgs {
  const BookingConfirmedArgs({required this.tickets});

  final List<TicketDetailsModel> tickets;
}

class TicketViewArgs {
  const TicketViewArgs({
    this.ticket,
    this.ticketId,
    this.isOfflineMode = false,
  });

  final TicketDetailsModel? ticket;
  final String? ticketId;
  final bool isOfflineMode;
}
