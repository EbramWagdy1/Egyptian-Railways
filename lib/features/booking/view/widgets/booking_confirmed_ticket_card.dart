import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

class BookingConfirmedTicketCard extends StatelessWidget {
  const BookingConfirmedTicketCard({
    super.key,
    required this.ticket,
  });

  final TicketDetailsModel ticket;

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ticket.fromStation} ${AppL10n.routeArrow} ${ticket.toStation}',
                        style: AppTextStyle.bodyBold.copyWith(fontSize: 16),
                      ),
                      Text(
                        '${AppStrings.train} ${ticket.trainNumber}',
                        style: AppTextStyle.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${ticket.dateLabel} · ${ticket.departureTime} ${AppL10n.routeArrow} ${ticket.arrivalTime}',
                    style: AppTextStyle.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 16,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
                  ),
                  Positioned(
                    left: -8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    right: -8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: const BoxDecoration(
                        color: AppColors.background,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  _TicketMetaRow(
                    label: AppStrings.passenger,
                    value: ticket.passengerName,
                  ),
                  const SizedBox(height: 10),
                  _TicketMetaRow(
                    label: AppStrings.carAndSeatSlash,
                    value: '${ticket.carNumber} / ${ticket.seatNumber}',
                  ),
                  const SizedBox(height: 10),
                  _TicketMetaRow(
                    label: AppStrings.status,
                    value: ticket.statusLabel,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TicketMetaRow extends StatelessWidget {
  const _TicketMetaRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyle.small),
        Text(value, style: AppTextStyle.bodyBold),
      ],
    );
  }
}
