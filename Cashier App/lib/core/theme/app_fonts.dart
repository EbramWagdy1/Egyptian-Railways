import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppFonts {
  AppFonts._();

  static const String reemKufi = 'ReemKufi';
  static const String cairo = 'Cairo';

  static const TextStyle displayTitle = TextStyle(
    fontFamily: reemKufi,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    color: AppColors.navyDark,
    height: 1.25,
  );

  static const TextStyle sectionTitle = TextStyle(
    fontFamily: reemKufi,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    color: AppColors.navyDark,
    height: 1.3,
  );

  // نصوص الواجهة بخط Cairo
  static const TextStyle subtitle = TextStyle(
    fontFamily: cairo,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.slateGray,
  );

  static const TextStyle bodyBold = TextStyle(
    fontFamily: cairo,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.navyDark,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: cairo,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: AppColors.navyDark,
  );

  static const TextStyle bodyRegular = TextStyle(
    fontFamily: cairo,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.slateGray,
  );

  static const TextStyle buttonText = TextStyle(
    fontFamily: cairo,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
}
