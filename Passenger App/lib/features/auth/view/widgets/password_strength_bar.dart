import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:flutter/material.dart';

class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({
    super.key,
    required this.password,
  });

  final String password;

  int get _score {
    if (password.isEmpty) return 0;
    int score = 0;
    if (password.length >= 6) score++;
    if (AppRegex.hasMinLength(password)) score++;
    if (AppRegex.hasNumber(password)) score++;
    if (AppRegex.hasUpperCase(password) ||
        AppRegex.hasSpecialCharacter(password)) {
      score++;
    }
    return score.clamp(1, 4);
  }

  Color get _activeColor {
    if (_score <= 1) return AppColors.error;
    if (_score == 2) return AppColors.warning;
    return AppColors.success;
  }

  String get _label {
    if (password.isEmpty) return '';
    if (_score <= 1) return AppStrings.passwordWeak;
    if (_score == 2) return AppStrings.passwordMedium;
    return AppStrings.passwordStrong;
  }

  @override
  Widget build(BuildContext context) {
    final score = _score;
    final activeColor = _activeColor;
    final label = _label;

    return Row(
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: AppTextStyle.captionBold.copyWith(color: activeColor),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 5,
                    decoration: BoxDecoration(
                      color: i < score ? activeColor : AppColors.line,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                if (i < 3) const SizedBox(width: 6),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
