import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/models.dart';

class IssuedTicketCard extends StatelessWidget {
  final TrainTripModel trip;
  final String fromStation;
  final String toStation;
  final List<int> seatNumbers;
  final int carriageNumber;

  const IssuedTicketCard({
    super.key,
    required this.trip,
    required this.fromStation,
    required this.toStation,
    required this.seatNumbers,
    required this.carriageNumber,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.navyDark,
              borderRadius: BorderRadius.vertical(top: Radius.circular(21)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'حجز جديد',
                      style: AppFonts.bodyBold
                          .copyWith(color: AppColors.mutedBlueGray),
                    ),
                    const StatusBadge(status: TicketStatusType.pending),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '$fromStation ← $toStation',
                  style: AppFonts.sectionTitle
                      .copyWith(color: AppColors.white, fontSize: 22),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      trip.departureTime,
                      style: AppFonts.bodyBold
                          .copyWith(color: AppColors.white, fontSize: 22),
                    ),
                    Text(
                      trip.arrivalTime,
                      style: AppFonts.bodyBold
                          .copyWith(color: AppColors.white, fontSize: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'قطار ${trip.trainNumber} · عربة $carriageNumber · كراسي ${seatNumbers.join(', ')}',
                  style: AppFonts.bodyRegular
                      .copyWith(color: AppColors.mutedBlueGray),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 28),
            child: Icon(
              Icons.qr_code_2_rounded,
              size: 165,
              color: AppColors.navyDark,
            ),
          ),
        ],
      ),
    );
  }
}
