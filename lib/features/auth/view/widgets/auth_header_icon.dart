import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:flutter/material.dart';

class AuthHeaderIcon extends StatelessWidget {
  const AuthHeaderIcon({
    super.key,
    required this.icon,
    this.size = 84,
    this.iconSize = 36,
  });

  final IconData icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.sky,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Icon(
            icon,
            size: iconSize,
            color: AppColors.ink,
          ),
        ),
      ),
    );
  }
}
