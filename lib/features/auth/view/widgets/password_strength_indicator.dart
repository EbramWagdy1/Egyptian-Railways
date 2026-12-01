import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/utils/regexes.dart';
import 'package:flutter/material.dart';

class PasswordStrengthIndicator extends StatelessWidget {
  const PasswordStrengthIndicator({
    super.key,
    required this.password,
  });

  final String password;

  int get _score {
    if (password.isEmpty) return 0;
    int score = 0;
    if (AppRegex.hasMinLength(password)) score++;
    if (AppRegex.hasNumber(password)) score++;
    if (AppRegex.hasLowerCase(password) && AppRegex.hasUpperCase(password)) score++;
    if (AppRegex.hasSpecialCharacter(password)) score++;
    return score;
  }

  String get _label {
    final s = _score;
    if (s >= 3) return AppStrings.passwordStrong;
    if (s == 2) return 'متوسطة';
    if (s == 1) return 'ضعيفة';
    return '';
  }

  Color get _activeColor {
    final s = _score;
    if (s >= 3) return AppColors.success;
    if (s == 2) return AppColors.warning;
    return AppColors.error;
  }

  @override
  Widget build(BuildContext context) {
    // In screenshot: 3 of 4 bars green, label 'قوية' on the right
    // If password is typed, dynamic score is used. If empty, default to 3 bars green as in static reference mock.
    final effectiveScore = password.isEmpty ? 3 : _score;
    final effectiveLabel = password.isEmpty ? AppStrings.passwordStrong : _label;
    final effectiveColor = password.isEmpty ? AppColors.success : _activeColor;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Arabic Strength Label
          Text(
            effectiveLabel,
            style: TextStyle(
              fontFamily: AppTextStyle.cairo,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              color: effectiveColor,
            ),
          ),
          const SizedBox(width: 8),
          // 4 Segmented Bars
          Row(
            children: List.generate(4, (index) {
              final isFilled = index < effectiveScore;
              return Container(
                width: 28,
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                decoration: BoxDecoration(
                  color: isFilled ? effectiveColor : AppColors.line,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
