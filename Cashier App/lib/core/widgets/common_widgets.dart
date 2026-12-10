import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_fonts.dart';
import '../constants/app_strings.dart';

class PrimaryActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  const PrimaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: AppColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: AppColors.white),
              const SizedBox(width: 8),
            ],
            Text(label, style: AppFonts.buttonText),
          ],
        ),
      ),
    );
  }
}

/// الزر الثانوي (رمادي مزرق أو أبيض بإطار)
class SecondaryActionButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onPressed;
  final bool isOutlined;

  const SecondaryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isOutlined = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isOutlined ? AppColors.white : AppColors.softBlueBg,
          foregroundColor: AppColors.navyDark,
          elevation: 0,
          side: isOutlined
              ? const BorderSide(color: AppColors.borderLight, width: 1.2)
              : BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: AppColors.navyDark),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: AppFonts.bodyBold.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class CircularBackButton extends StatelessWidget {
  final VoidCallback? onTap;
  const CircularBackButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => Navigator.maybePop(context),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 42,
        height: 42,
        decoration: const BoxDecoration(
          color: AppColors.softBlueBg,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.arrow_forward,
          color: AppColors.navyDark,
          size: 20,
        ),
      ),
    );
  }
}

enum TicketStatusType { pending, activated, cancelled }

class StatusBadge extends StatelessWidget {
  final TicketStatusType status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color textColor;
    String text;

    switch (status) {
      case TicketStatusType.pending:
        bg = AppColors.warningBg;
        textColor = AppColors.warningBrown;
        text = 'بانتظار التفعيل';
        break;
      case TicketStatusType.activated:
        bg = AppColors.successBg;
        textColor = AppColors.successGreen;
        text = 'مفعّلة';
        break;
      case TicketStatusType.cancelled:
        bg = AppColors.errorBg;
        textColor = AppColors.primaryRed;
        text = 'ملغاة';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppFonts.cairo,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class AppBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.home_outlined, Icons.home, AppStrings.navHome),
      (Icons.confirmation_number_outlined, Icons.confirmation_number, AppStrings.navBooking),
      (Icons.check, Icons.check, AppStrings.navActivate),
      (Icons.receipt_long_outlined, Icons.receipt_long, AppStrings.navTransactions),
      (Icons.access_time, Icons.access_time_filled, AppStrings.navShift),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.borderLight, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final isSelected = index == currentIndex;
            final color = isSelected ? AppColors.primaryRed : AppColors.slateGray;
            return InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? items[index].$2 : items[index].$1,
                      color: color,
                      size: 23,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      items[index].$3,
                      style: TextStyle(
                        fontFamily: AppFonts.cairo,
                        fontSize: 11,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
