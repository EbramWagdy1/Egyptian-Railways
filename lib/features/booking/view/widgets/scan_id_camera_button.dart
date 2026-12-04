import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class ScanIdCameraButton extends StatelessWidget {
  const ScanIdCameraButton({
    super.key,
    this.onTap,
  });

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sky,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: const SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 20,
                color: AppColors.ink,
              ),
              SizedBox(width: 8),
              Text(
                AppStrings.scanNationalIdCamera,
                style: AppTextStyle.bodyBold,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
