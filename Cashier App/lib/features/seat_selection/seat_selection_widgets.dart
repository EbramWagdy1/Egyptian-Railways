import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';

class SeatLegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool hasBorder;

  const SeatLegendItem({
    super.key,
    required this.color,
    required this.label,
    this.hasBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(5),
            border: hasBorder ? Border.all(color: AppColors.borderLight) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppFonts.subtitle),
      ],
    );
  }
}

class SeatTile extends StatelessWidget {
  final int seatNumber;
  final bool isBooked;
  final bool isSelected;
  final VoidCallback? onTap;

  const SeatTile({
    super.key,
    required this.seatNumber,
    required this.isBooked,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = AppColors.white;
    Color textColor = AppColors.navyDark;
    Border? border = Border.all(color: AppColors.borderLight);

    if (isBooked) {
      bg = AppColors.borderLight;
      textColor = AppColors.mutedBlueGray;
      border = null;
    } else if (isSelected) {
      bg = AppColors.primaryRed;
      textColor = AppColors.white;
      border = null;
    }

    return InkWell(
      onTap: isBooked ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: border,
        ),
        child: Text(
          '$seatNumber',
          style: TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
