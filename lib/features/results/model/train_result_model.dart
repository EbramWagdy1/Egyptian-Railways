import 'package:egyptianrailways/features/booking/model/booking_models.dart';

enum TrainStatus {
  onTime,
  delayed,
  full,
}

enum TrainFilter {
  all('الكل'),
  fastest('الأسرع'),
  firstClass('أولى'),
  ac('مكيف');

  const TrainFilter(this.label);

  final String label;
}

class ResultsArgs {
  const ResultsArgs({
    required this.fromStation,
    required this.toStation,
    required this.departureDate,
    this.returnDate,
    this.isRoundTrip = false,
    this.isReturnLeg = false,
    this.outboundTicket,
    this.fromStationId,
    this.toStationId,
    this.isQuickBook = false,
  });

  final String fromStation;
  final String toStation;
  final DateTime departureDate;
  final DateTime? returnDate;
  final bool isRoundTrip;
  final bool isReturnLeg;
  final TicketDetailsModel? outboundTicket;
  final String? fromStationId;
  final String? toStationId;
  final bool isQuickBook;
}

class TrainResultModel {
  const TrainResultModel({
    this.tripRunId = '',
    required this.trainNumber,
    required this.title,
    required this.status,
    required this.statusLabel,
    this.departureTime = '',
    this.arrivalTime = '',
    this.durationAndClass = '',
    this.durationMinutes = 0,
    this.seatsLeftLabel,
    this.isFirstClass = false,
    this.isAc = false,
    this.isFull = false,
    this.isAlertSubscribed = false,
  });

  final String tripRunId;
  final String trainNumber;
  final String title;
  final TrainStatus status;
  final String statusLabel;
  final String departureTime;
  final String arrivalTime;
  final String durationAndClass;
  final int durationMinutes;
  final String? seatsLeftLabel;
  final bool isFirstClass;
  final bool isAc;
  final bool isFull;
  final bool isAlertSubscribed;

  static String _formatTrainTitle(String rawNumber, String rawName) {
    final cleanNumber = rawNumber
        .replaceFirst(RegExp(r'^DEMO-', caseSensitive: false), '')
        .trim();
    final lowerName = rawName.toLowerCase();
    String cleanName;
    if (lowerName.contains('vip')) {
      cleanName = 'VIP';
    } else if (lowerName.contains('mixed-class')) {
      cleanName = 'متعدد الدرجات';
    } else if (lowerName.contains('tahya') || lowerName.contains('تحيا مصر')) {
      cleanName = 'تحيا مصر';
    } else {
      cleanName = rawName
          .replaceAll(RegExp(r'\(demo\)', caseSensitive: false), '')
          .replaceAll(RegExp(r'\bservice\b', caseSensitive: false), '')
          .trim();
    }
    if (cleanName.isEmpty) return cleanNumber;
    if (cleanNumber.isEmpty) return cleanName;
    return '$cleanNumber · $cleanName';
  }

  factory TrainResultModel.fromJson(Map<String, dynamic> json) {
    final rawNumber =
        (json['trainNumber'] ?? json['trainNo'] ?? '').toString();
    final trainName =
        (json['trainName'] ?? json['trainType'] ?? json['title'] ?? '').toString();
    final trainNumber = rawNumber
        .replaceFirst(RegExp(r'^DEMO-', caseSensitive: false), '')
        .trim();
    final title = (json['title'] != null && json['title'].toString().isNotEmpty)
        ? json['title'].toString()
        : _formatTrainTitle(rawNumber, trainName);

    final depDt = DateTime.tryParse((json['departure'] ?? '').toString())?.toLocal();
    final arrDt = DateTime.tryParse((json['arrival'] ?? '').toString())?.toLocal();

    String formatHm(DateTime? dt, String fallback) {
      if (dt == null) return fallback;
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }

    final departureTime = formatHm(
      depDt,
      (json['departureTime'] ?? json['departTime'] ?? '').toString(),
    );
    final arrivalTime = formatHm(
      arrDt,
      (json['arrivalTime'] ?? json['arriveTime'] ?? '').toString(),
    );

    int durationMinutes = json['durationMinutes'] is int
        ? json['durationMinutes'] as int
        : int.tryParse(json['durationMinutes']?.toString() ?? '') ?? 0;
    if (durationMinutes == 0 && depDt != null && arrDt != null) {
      durationMinutes = arrDt.difference(depDt).inMinutes.clamp(0, 10000);
    }

    final rawClasses = json['classes'];
    int totalSeats = 0;
    bool hasVipOrFirst = false;
    bool hasAc = false;
    final classNamesAr = <String>[];

    if (rawClasses is List) {
      for (final item in rawClasses) {
        if (item is! Map) continue;
        final cls = (item['class'] ?? '').toString();
        final seats = item['seatsAvailable'] is int
            ? item['seatsAvailable'] as int
            : int.tryParse(item['seatsAvailable']?.toString() ?? '') ?? 0;
        totalSeats += seats;

        final lower = cls.toLowerCase();
        if (lower.contains('vip') || lower.contains('first')) {
          hasVipOrFirst = true;
          if (seats > 0) classNamesAr.add(lower.contains('vip') ? 'VIP' : 'أولى');
        } else if (lower.contains('air') || lower.contains('ac')) {
          hasAc = true;
          if (seats > 0) classNamesAr.add('مكيف');
        } else if (lower.contains('econ')) {
          if (seats > 0) classNamesAr.add('اقتصادية');
        }
      }
    } else if (json['availableSeats'] != null) {
      totalSeats = int.tryParse(json['availableSeats'].toString()) ?? 0;
    }

    final isBookable = json['isBookable'] != false;
    final isFull =
        json['isFull'] == true || !isBookable || (rawClasses is List && totalSeats == 0);

    final delayMinutes = json['delayMinutes'] is int
        ? json['delayMinutes'] as int
        : int.tryParse(json['delayMinutes']?.toString() ?? '') ?? 0;

    final statusRaw = (json['status'] ?? '').toString().toLowerCase();
    final TrainStatus status;
    if (isFull) {
      status = TrainStatus.full;
    } else if (delayMinutes > 0 || statusRaw.contains('delay')) {
      status = TrainStatus.delayed;
    } else {
      status = TrainStatus.onTime;
    }

    final statusLabel = (json['statusLabel'] ??
            (isFull
                ? 'مكتمل'
                : (delayMinutes > 0 ? 'متأخر $delayMinutes د' : 'في الميعاد')))
        .toString();

    final seatsLeftLabel = json['seatsLeftLabel']?.toString() ??
        (totalSeats > 0 ? 'متبقي $totalSeats كرسي' : null);

    String durationLabel = '';
    if (durationMinutes > 0) {
      final h = durationMinutes ~/ 60;
      final m = durationMinutes % 60;
      durationLabel = m > 0 ? '$h س $m د' : '$h س';
    }
    final classSummary = classNamesAr.isNotEmpty ? classNamesAr.join(' · ') : '';
    final durationAndClass = (json['durationAndClass'] ??
            [durationLabel, classSummary].where((s) => s.isNotEmpty).join(' · '))
        .toString();

    return TrainResultModel(
      tripRunId: (json['tripRunId'] ?? json['id'] ?? trainNumber).toString(),
      trainNumber: trainNumber,
      title: title,
      status: status,
      statusLabel: statusLabel,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      durationAndClass: durationAndClass,
      durationMinutes: durationMinutes,
      seatsLeftLabel: seatsLeftLabel,
      isFirstClass: json['isFirstClass'] == true || hasVipOrFirst,
      isAc: json['isAc'] == true || hasAc || hasVipOrFirst,
      isFull: isFull,
      isAlertSubscribed: json['isAlertSubscribed'] == true,
    );
  }
}
