import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AuthHeroIcon extends StatelessWidget {
  const AuthHeroIcon({
    super.key,
    required this.icon,
  });

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 84,
        height: 84,
        decoration: const BoxDecoration(
          color: AppColors.sky,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 34,
          color: AppColors.textMuted,
        ),
      ),
    );
  }
}
