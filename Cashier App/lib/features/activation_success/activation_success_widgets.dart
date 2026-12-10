import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';

class ActivatedTicketSummaryCard extends StatelessWidget {
  final String routeText;
  final String coachSeatText;

  const ActivatedTicketSummaryCard({
    super.key,
    required this.routeText,
    required this.coachSeatText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('القطر', style: AppFonts.subtitle),
              Text(routeText, style: AppFonts.bodyBold),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(AppStrings.coachAndSeat, style: AppFonts.subtitle),
              Text(coachSeatText, style: AppFonts.bodyBold),
            ],
          ),
        ],
      ),
    );
  }
}
