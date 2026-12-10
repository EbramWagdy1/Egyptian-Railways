import '../core/widgets/common_widgets.dart';

class StaffSessionModel {
  final String employeeCode;
  final String employeeName;
  final String stationName;
  final String windowName;
  final String shiftTime;

  const StaffSessionModel({
    required this.employeeCode,
    required this.employeeName,
    required this.stationName,
    required this.windowName,
    required this.shiftTime,
  });
}

class TrainTripModel {
  final String id;
  final String trainNumber;
  final String trainClass;
  final String departureTime;
  final String arrivalTime;
  final num price;
  final int availableSeats;
  final bool lowSeatsWarning;
  final bool isBookable;

  const TrainTripModel({
    required this.id,
    required this.trainNumber,
    required this.trainClass,
    required this.departureTime,
    required this.arrivalTime,
    required this.price,
    required this.availableSeats,
    this.lowSeatsWarning = false,
    this.isBookable = true,
  });

  factory TrainTripModel.fromJson(Map<String, dynamic> json) {
    final classes = json['classes'] as List? ?? const [];
    final classOptions = classes.whereType<Map>().map(
          (item) => Map<String, dynamic>.from(item),
        );
    final classList = classOptions.toList();
    final selectedClass = classList.firstWhere(
      (item) => _int(item['seatsAvailable']) > 0,
      orElse: () => classList.isEmpty ? <String, dynamic>{} : classList.first,
    );
    final availableSeats = _int(
      selectedClass['seatsAvailable'] ?? selectedClass['availableSeats'],
    );
    return TrainTripModel(
      id: json['tripRunId']?.toString() ?? '',
      trainNumber: json['trainNumber']?.toString() ?? '',
      trainClass: selectedClass['class']?.toString() ??
          selectedClass['name']?.toString() ??
          selectedClass['className']?.toString() ??
          selectedClass['travelClass']?.toString() ??
          '',
      departureTime: _time(json['departure']),
      arrivalTime: _time(json['arrival']),
      price: _amount(selectedClass['price'] ?? selectedClass['basePrice']),
      availableSeats: availableSeats,
      lowSeatsWarning: availableSeats < 6,
      isBookable: json['isBookable'] == true && availableSeats > 0,
    );
  }
}

class TicketTransactionModel {
  final String ticketCode;
  final String fromStation;
  final String toStation;
  final String trainNumber;
  final String dateText;
  final String departureTime;
  final String arrivalTime;
  final int coachNumber;
  final int seatNumber;
  final num price;
  final String timeStamp;
  final DateTime? occurredAt;
  final String paymentMethod;
  final String bookingChannel;
  final TicketStatusType status;

  const TicketTransactionModel({
    required this.ticketCode,
    required this.fromStation,
    required this.toStation,
    required this.trainNumber,
    required this.dateText,
    required this.departureTime,
    required this.arrivalTime,
    required this.coachNumber,
    required this.seatNumber,
    required this.price,
    required this.timeStamp,
    this.occurredAt,
    required this.paymentMethod,
    required this.bookingChannel,
    required this.status,
  });

  factory TicketTransactionModel.fromJson(Map<String, dynamic> json) {
    final statusText = json['status']?.toString().toLowerCase() ?? '';
    final typeText = json['type']?.toString().toLowerCase() ?? '';
    final status = typeText.contains('cancell') || statusText.contains('cancel')
        ? TicketStatusType.cancelled
        : typeText.contains('activ') ||
                statusText.contains('activ') ||
                statusText.contains('complet')
            ? TicketStatusType.activated
            : TicketStatusType.pending;
    final time = DateTime.tryParse(json['time']?.toString() ?? '');
    return TicketTransactionModel(
      ticketCode: json['reference']?.toString() ?? '',
      fromStation: json['fromStation']?.toString() ?? '',
      toStation: json['toStation']?.toString() ?? '',
      trainNumber: json['trainNumber']?.toString() ?? '',
      dateText: json['travelDate']?.toString() ?? '',
      departureTime: json['departure']?.toString() ?? '',
      arrivalTime: json['arrival']?.toString() ?? '',
      coachNumber: _int(json['carriageNumber']),
      seatNumber: _int(json['seatNumber']),
      price: _amount(json['amount'] ?? json['price']),
      timeStamp: time == null
          ? ''
          : '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
      occurredAt: time,
      paymentMethod: json['paymentMethod']?.toString() ?? '',
      bookingChannel: json['type']?.toString() ?? '',
      status: status,
    );
  }

  static List<TicketTransactionModel> latestPerTicket(
    Iterable<TicketTransactionModel> transactions,
  ) {
    final latest = <String, TicketTransactionModel>{};
    var index = 0;
    for (final transaction in transactions) {
      final ticketCode = transaction.ticketCode;
      final key = ticketCode.isEmpty ? '\u0000$index' : ticketCode;
      index++;
      final current = latest[key];
      if (current == null ||
          (transaction.occurredAt != null &&
              (current.occurredAt == null ||
                  !transaction.occurredAt!.isBefore(current.occurredAt!))) ||
          (transaction.occurredAt == null && current.occurredAt == null)) {
        latest[key] = transaction;
      }
    }
    return latest.values.toList();
  }
}

class ShiftSummaryModel {
  final int soldCount;
  final int activatedCount;
  final int cancelledCount;
  final int finesCount;
  final num cashRevenue;
  final int cashPercentage;
  final num cardRevenue;
  final int cardPercentage;
  final num walletRevenue;
  final int walletPercentage;
  final num totalRevenue;
  final int pendingTicketsNextShift;

  const ShiftSummaryModel({
    required this.soldCount,
    required this.activatedCount,
    required this.cancelledCount,
    required this.finesCount,
    required this.cashRevenue,
    required this.cashPercentage,
    required this.cardRevenue,
    required this.cardPercentage,
    required this.walletRevenue,
    required this.walletPercentage,
    required this.totalRevenue,
    required this.pendingTicketsNextShift,
  });

  factory ShiftSummaryModel.fromJson(Map<String, dynamic> json) {
    final sales = _amount(json['sales']);
    final fines = _amount(json['finesCollected']);
    final refunds = _amount(json['refunds']);
    final total = sales + fines - refunds;
    return ShiftSummaryModel(
      soldCount: _int(json['sold']),
      activatedCount: _int(json['activated']),
      cancelledCount: _int(json['cancelled']),
      finesCount: _int(json['fines']),
      cashRevenue: total,
      cashPercentage: 100,
      cardRevenue: 0,
      cardPercentage: 0,
      walletRevenue: 0,
      walletPercentage: 0,
      totalRevenue: total,
      pendingTicketsNextShift: _int(json['waitingForActivation']),
    );
  }
}

int _int(dynamic value) {
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ??
      double.tryParse(value?.toString() ?? '')?.round() ??
      0;
}

num _amount(dynamic value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

String _time(dynamic value) {
  final date = DateTime.tryParse(value?.toString() ?? '');
  if (date == null) return '';
  return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
