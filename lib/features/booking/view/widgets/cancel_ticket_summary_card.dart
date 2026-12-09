import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

class CancelTicketSummaryCard extends StatelessWidget {
  const CancelTicketSummaryCard({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ticket.fromStation} ${AppL10n.routeArrow} ${ticket.toStation}',
                style: AppTextStyle.bodyBold.copyWith(fontSize: 15),
              ),
              Text(
                '${AppStrings.train} ${ticket.trainNumber}',
                style: AppTextStyle.caption,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${ticket.dateLabel} · ${ticket.departureTime} · ${AppStrings.carAndSeat(ticket.carNumber, ticket.seatNumber)}',
            style: AppTextStyle.caption,
          ),
        ],
      ),
    );
  }
}
