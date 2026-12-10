import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';
import 'package:flutter/material.dart';

class AccountTypeToggle extends StatelessWidget {
  const AccountTypeToggle({
    super.key,
    required this.selectedType,
    required this.onChanged,
  });

  final SignupAccountType selectedType;
  final ValueChanged<SignupAccountType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.sky,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: AppStrings.egyptian,
              isSelected: selectedType == SignupAccountType.egyptian,
              onTap: () => onChanged(SignupAccountType.egyptian),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: AppStrings.foreigner,
              isSelected: selectedType == SignupAccountType.foreigner,
              onTap: () => onChanged(SignupAccountType.foreigner),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.card : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: isSelected
              ? AppTextStyle.smallBold
              : AppTextStyle.smallSemiBold.copyWith(
                  color: AppColors.textMuted,
                ),
        ),
      ),
    );
  }
}
