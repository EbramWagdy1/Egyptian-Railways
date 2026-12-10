import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models.dart';

class ActivateModeSwitcher extends StatelessWidget {
  final bool isBookingNumberMode;
  final ValueChanged<bool> onChanged;

  const ActivateModeSwitcher({
    super.key,
    required this.isBookingNumberMode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.softBlueBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => onChanged(true),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isBookingNumberMode
                      ? AppColors.navyDark
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  AppStrings.bookingNumber,
                  style: TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: isBookingNumberMode
                        ? AppColors.white
                        : AppColors.slateGray,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => onChanged(false),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: !isBookingNumberMode
                      ? AppColors.navyDark
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  'QR',
                  style: TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: !isBookingNumberMode
                        ? AppColors.white
                        : AppColors.slateGray,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TicketPreviewCard extends StatelessWidget {
  final TicketTransactionModel ticket;
  final String? passengerName;
  final String? nationalId;
  final String? passportNumber;

  const TicketPreviewCard({
    super.key,
    required this.ticket,
    this.passengerName,
    this.nationalId,
    this.passportNumber,
  });

  String _formatPaymentMethod(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'نقدي';
      case 'card':
        return 'بطاقة';
      case 'wallet':
        return 'محفظة';
      default:
        return method;
    }
  }

  Widget _detailRow(String label, String value, {bool isLtr = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppFonts.subtitle),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              style: AppFonts.bodyBold,
              textDirection: isLtr ? TextDirection.ltr : null,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = passengerName?.trim() ?? '';
    final idNumber = nationalId?.trim() ?? '';
    final passport = passportNumber?.trim() ?? '';
    final payment = ticket.paymentMethod.trim();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(ticket.ticketCode, style: AppFonts.bodyBold),
              StatusBadge(status: ticket.status),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${ticket.fromStation} ← ${ticket.toStation} · قطار ${ticket.trainNumber}',
            style: AppFonts.sectionTitle.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 12),
          if (name.isNotEmpty) _detailRow('الراكب', name),
          if (idNumber.isNotEmpty)
            _detailRow('الرقم القومي', idNumber, isLtr: true),
          if (passport.isNotEmpty)
            _detailRow('رقم جواز السفر', passport, isLtr: true),
          _detailRow(
            AppStrings.coachAndSeat,
            '${ticket.coachNumber} · ${ticket.seatNumber}',
          ),
          if (ticket.price > 0)
            _detailRow(
              AppStrings.ticketPrice,
              '${formatCurrencyAmount(ticket.price)} ${AppStrings.currency}',
            ),
          if (payment.isNotEmpty)
            _detailRow(AppStrings.payment, _formatPaymentMethod(payment)),
        ],
      ),
    );
  }
}
