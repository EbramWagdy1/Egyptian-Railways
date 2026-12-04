import 'package:egyptianrailways/features/booking/model/booking_models.dart';

class BookingDummyData {
  BookingDummyData._();

  static const PassengerModel defaultPassenger = PassengerModel(
    fullName: 'إبرام سامي',
    nationalId: '29905121801234',
    ticketType: 'عادي',
    relationship: 'أسرة / صديق',
  );

  static const List<String> ticketTypes = [
    'عادي',
    'طالب',
    'كبار السن',
    'ذوي الهمم',
  ];

  static const List<String> relationships = [
    'أسرة / صديق',
    'أب / أم',
    'أخ / أخت',
    'زوج / زوجة',
    'ابن / ابنة',
  ];

  static const TicketDetailsModel sampleTicket = TicketDetailsModel(
    trainNumber: '971',
    fromStation: 'أسيوط',
    toStation: 'القاهرة',
    dateLabel: 'الجمعة 9 يونيو',
    departureTime: '07:05',
    arrivalTime: '13:05',
    carNumber: '5',
    seatNumber: '1',
    platform: '3',
    passengerName: 'إبرام سامي',
    bookingNumber: 'ENR-48213907',
    bookingDateLabel: '6 يونيو 2023',
    activationDeadline: '06:35',
  );
}
