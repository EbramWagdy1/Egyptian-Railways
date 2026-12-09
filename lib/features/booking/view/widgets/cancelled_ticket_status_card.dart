import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

class CancelledTicketStatusCard extends StatelessWidget {
  const CancelledTicketStatusCard({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  @override
  Widget build(BuildContext context) {
    final lowerStatus = ticket.rawStatus.trim().toLowerCase();
    final isAutoCancelled = lowerStatus.contains('autocancel') ||
        lowerStatus.contains('expired') ||
        (ticket.fineAmount != null && ticket.fineAmount! > 0);
    final badgeLabel =
        isAutoCancelled ? AppStrings.autoCancelled : AppStrings.tripsCancelled;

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
                style: AppTextStyle.sectionTitle,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: AppColors.errorBg,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  badgeLabel,
                  style: AppTextStyle.badge.copyWith(
                    color: AppColors.errorText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${AppStrings.trainNumber(ticket.trainNumber)} · ${ticket.dateLabel} · ${ticket.departureTime}',
            style: AppTextStyle.caption,
          ),
          const SizedBox(height: 6),
          Text(
            AppStrings.carAndSeat(ticket.carNumber, ticket.seatNumber),
            style: AppTextStyle.caption,
          ),
        ],
      ),
    );
  }
}
