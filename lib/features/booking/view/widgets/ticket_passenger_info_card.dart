import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:flutter/material.dart';

class TicketPassengerInfoCard extends StatelessWidget {
  const TicketPassengerInfoCard({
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
        children: [
          _InfoRow(
            label: AppStrings.passenger,
            value: ticket.passengerName,
          ),
          const SizedBox(height: 10),
          _InfoRow(
            label: AppStrings.bookingNumber,
            value: ticket.bookingNumber,
          ),
          const SizedBox(height: 10),
          _InfoRow(
            label: AppStrings.bookingDate,
            value: ticket.bookingDateLabel,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
