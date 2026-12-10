import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';

class FineTicketHeaderCard extends StatelessWidget {
  final String route;
  final String departure;
  final String arrival;
  final String details;
  const FineTicketHeaderCard({
    super.key,
    required this.route,
    required this.departure,
    required this.arrival,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navyDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            route,
            style: AppFonts.sectionTitle
                .copyWith(color: AppColors.white, fontSize: 22),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                arrival,
                style: AppFonts.bodyBold
                    .copyWith(color: AppColors.white, fontSize: 22),
              ),
              Text(
                departure,
                style: AppFonts.bodyBold
                    .copyWith(color: AppColors.white, fontSize: 22),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            details,
            style: AppFonts.bodyRegular
                .copyWith(color: AppColors.mutedBlueGray),
          ),
        ],
      ),
    );
  }
}

class DueFineAlertCard extends StatelessWidget {
  final String message;
  const DueFineAlertCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            AppStrings.dueFineTitle,
            style: AppFonts.bodyBold.copyWith(color: AppColors.primaryRed),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: AppFonts.bodyMedium.copyWith(color: AppColors.navyDark),
            textAlign: TextAlign.right,
          ),
        ],
      ),
    );
  }
}
