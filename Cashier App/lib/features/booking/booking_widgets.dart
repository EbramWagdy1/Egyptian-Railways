import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';

class TripOptionCard extends StatelessWidget {
  final TrainTripModel trip;
  final bool isSelected;
  final VoidCallback onTap;

  const TripOptionCard({
    super.key,
    required this.trip,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? AppColors.primaryRed : AppColors.borderLight,
            width: isSelected ? 1.8 : 1.0,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${trip.arrivalTime} ← ${trip.departureTime}',
                  style: AppFonts.bodyBold.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  'قطار ${trip.trainNumber} · ${trip.trainClass}',
                  style: AppFonts.bodyRegular,
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${formatCurrencyAmount(trip.price)} ${AppStrings.currency}',
                  style: AppFonts.bodyBold.copyWith(fontSize: 17),
                ),
                const SizedBox(height: 4),
                Text(
                  '${trip.availableSeats} مقعد',
                  style: TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: trip.lowSeatsWarning
                        ? AppColors.warningBrown
                        : AppColors.successGreen,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
