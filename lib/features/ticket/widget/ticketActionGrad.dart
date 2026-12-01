import 'package:flutter/material.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';

class TicketActionButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final Color? textColor;

  const TicketActionButton({
    super.key,
    required this.title,
    this.onPressed,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: 369,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.card,
          foregroundColor: textColor ?? AppColors.textPrimary,
          elevation: 0,
          side: const BorderSide(color: AppColors.line),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Cairo',
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
