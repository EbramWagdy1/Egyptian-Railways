import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class AccountSupportCard extends StatelessWidget {
  const AccountSupportCard({
    super.key,
    required this.versionShort,
  });

  final String versionShort;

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                AppStrings.support,
                style: AppTextStyle.bodyBold,
              ),
              Text(
                AppStrings.supportHours,
                style: AppTextStyle.captionBold.copyWith(
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.callUs,
                style: AppTextStyle.bodySemiBold,
              ),
              Text(
                AppStrings.supportHotline,
                style: AppTextStyle.caption,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                AppStrings.appVersion,
                style: AppTextStyle.small,
              ),
              Text(
                versionShort,
                style: AppTextStyle.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
