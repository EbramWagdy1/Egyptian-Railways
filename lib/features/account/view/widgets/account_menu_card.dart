import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class AccountMenuCard extends StatelessWidget {
  const AccountMenuCard({
    super.key,
    required this.savedPassengersCount,
    required this.biometricEnabled,
    required this.language,
    required this.fontSize,
    this.onSavedPassengersTap,
    this.onSettingsTap,
    this.onSuggestionsTap,
    this.onLogoutTap,
  });

  final int savedPassengersCount;
  final bool biometricEnabled;
  final String language;
  final String fontSize;
  final VoidCallback? onSavedPassengersTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onSuggestionsTap;
  final VoidCallback? onLogoutTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
          _MenuRow(
            title: AppStrings.savedPassengers,
            trailingText: '$savedPassengersCount ‹',
            onTap: onSavedPassengersTap,
          ),
          _MenuRow(
            title: AppStrings.loginWithBiometric,
            trailingText:
                biometricEnabled ? AppStrings.enabled : AppStrings.disabled,
            onTap: onSettingsTap,
          ),
          _MenuRow(
            title: AppStrings.language,
            trailingText: language,
            onTap: onSettingsTap,
          ),
          _MenuRow(
            title: AppStrings.fontSize,
            trailingText: fontSize,
            onTap: onSettingsTap,
          ),
          _MenuRow(
            title: AppStrings.suggestionsComplaints,
            trailingText: '‹',
            onTap: onSuggestionsTap,
          ),
          _MenuRow(
            title: AppStrings.logout,
            titleColor: AppColors.primary,
            isBoldTitle: true,
            onTap: onLogoutTap,
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.title,
    this.trailingText,
    this.titleColor = AppColors.ink,
    this.isBoldTitle = false,
    this.onTap,
  });

  final String title;
  final String? trailingText;
  final Color titleColor;
  final bool isBoldTitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: (isBoldTitle
                      ? AppTextStyle.bodyBold
                      : AppTextStyle.bodySemiBold)
                  .copyWith(color: titleColor),
            ),
            if (trailingText != null)
              Text(
                trailingText!,
                style: AppTextStyle.caption,
              ),
          ],
        ),
      ),
    );
  }
}
