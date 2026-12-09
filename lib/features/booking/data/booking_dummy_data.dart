import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';

class BookingDummyData {
  BookingDummyData._();

  static PassengerModel get defaultPassenger => PassengerModel(
        fullName: AppStrings.samplePassengerName,
        nationalId: '29905121801234',
        ticketType: AppStrings.passengerTypeRegular,
        relationship: AppStrings.relFamilyFriend,
      );

  static List<String> get ticketTypes => [
        AppStrings.passengerTypeRegular,
        AppStrings.ticketTypeStudent,
        AppStrings.ticketTypeSenior,
        AppStrings.ticketTypeSpecialNeeds,
      ];

  static List<String> get relationships => [
        AppStrings.relFamilyFriend,
        AppStrings.relParent,
        AppStrings.relSibling,
        AppStrings.relSpouse,
        AppStrings.relChild,
      ];

  static TicketDetailsModel get sampleTicket => TicketDetailsModel(
        trainNumber: '971',
        fromStation: AppL10n.localizeStation('أسيوط'),
        toStation: AppL10n.localizeStation('القاهرة'),
        dateLabel: AppL10n.formatFullDate(DateTime(2023, 6, 9)),
        departureTime: '07:05',
        arrivalTime: '13:05',
        carNumber: '5',
        seatNumber: '1',
        platform: '3',
        passengerName: AppStrings.samplePassengerName,
        bookingNumber: 'ENR-48213907',
        bookingDateLabel: AppL10n.formatDayMonthYear(DateTime(2023, 6, 6)),
        activationDeadline: '06:35',
      );
}
