String _localizeStationName(String raw) {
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
      return 'بانتظار التفعيل';
    }
    if (lower == 'activated' || lower == 'active') {
      return 'مفعّلة';
    }
    if (lower == 'scheduled' || lower == 'ontime' || lower == 'upcoming') {
      return 'في الميعاد';
    }
    if (lower == 'inprogress') return 'في الطريق';
    if (lower == 'confirmed') return 'مؤكد';
    if (lower == 'completed') return 'اكتملت';
    if (lower == 'autocancelled') return 'اتلغت تلقائي';
    if (lower.contains('delay')) return 'متأخر';
    if (lower.contains('cancel')) return 'ملغاة';
    return raw.isEmpty ? 'بانتظار التفعيل' : raw;
  }

  static String _formatStartsIn(DateTime? startsAt) {
    if (startsAt == null) return '';
    final diff = startsAt.difference(DateTime.now());
    if (diff.isNegative) return 'انطلق';
    final days = diff.inDays;
    final hours = diff.inHours % 24;
    final mins = diff.inMinutes % 60;
    if (days > 0) {
      return hours > 0 ? '$days ي $hours س' : '$days ي';
    }
    if (hours > 0) {
      return mins > 0 ? '$hours س $mins د' : '$hours س';
    }
    return '$mins د';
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
        (json['statusLabel'] ?? json['status'] ?? 'في الميعاد').toString();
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
      fromStation: _localizeStationName(
        (json['fromStation'] ?? json['fromStationName'] ?? '').toString(),
      ),
      platform: (json['platform'] ?? json['platformNumber'] ?? '-').toString(),
      toStation: _localizeStationName(
        (json['toStation'] ?? json['toStationName'] ?? '').toString(),
      ),
      carNumber:
          (json['carNumber'] ?? json['carriageNumber'] ?? '-').toString(),
      seatNumber: (json['seatNumber'] ?? json['seatNo'] ?? '-').toString(),
      startsIn:
          startsInRaw.isNotEmpty ? startsInRaw : _formatStartsIn(startsDt),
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

  static String _localizeDay(String day) {
    const days = <String, String>{
      'saturday': 'كل سبت',
      'sunday': 'كل أحد',
      'monday': 'كل إثنين',
      'tuesday': 'كل ثلاثاء',
      'wednesday': 'كل أربعاء',
      'thursday': 'كل خميس',
      'friday': 'كل جمعة',
    };
    return days[day.trim().toLowerCase()] ?? day;
  }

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
          ? _localizeDay(rawDays.first.toString())
          : '';
      schedule = [dayLabel, depTime].where((s) => s.isNotEmpty).join(' · ');
    }

    return FrequentRouteModel(
      fromStation: _localizeStationName(
        (json['fromStation'] ?? json['fromStationName'] ?? '').toString(),
      ),
      toStation: _localizeStationName(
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
