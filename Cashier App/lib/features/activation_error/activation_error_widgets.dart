import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';

class SupervisorWarningBanner extends StatelessWidget {
  const SupervisorWarningBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.errorBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(
            child: Text(
              AppStrings.referToSupervisorNote,
              style: AppFonts.bodyMedium.copyWith(color: AppColors.primaryRed),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(width: 10),
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.primaryRed, size: 22),
        ],
      ),
    );
  }
}
