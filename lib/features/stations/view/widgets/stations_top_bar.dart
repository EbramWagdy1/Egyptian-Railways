import 'package:egyptianrailways/core/utils/app_assets.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_circle_icon_button.dart';
import 'package:flutter/material.dart';

class StationsTopBar extends StatelessWidget {
  const StationsTopBar({
    super.key,
    this.onBackTap,
  });

  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CustomCircleIconButton(
            assetPath: AppAssets.iconBack,
            backgroundColor: AppColors.sky,
            iconColor: AppColors.ink,
            onTap: onBackTap,
          ),
          const SizedBox(width: 10),
          const Text(
            AppStrings.stations,
            style: AppTextStyle.h3,
          ),
        ],
      ),
    );
  }
}
