import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';

class HomeActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool isDark;
  final VoidCallback onTap;

  const HomeActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: 145,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: isDark ? AppColors.navyDark : AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: isDark
                ? null
                : Border.all(color: AppColors.borderLight, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.primaryRed : AppColors.softBlueBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: isDark ? AppColors.white : AppColors.navyDark,
                  size: 24,
                ),
              ),
              Text(
                title,
                style: AppFonts.sectionTitle.copyWith(
                  fontSize: 18,
                  color: isDark ? AppColors.white : AppColors.navyDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RecentTransactionTile extends StatelessWidget {
  final TicketTransactionModel transaction;
  final VoidCallback onTap;

  const RecentTransactionTile({
    super.key,
    required this.transaction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transaction.ticketCode, style: AppFonts.bodyBold),
                const SizedBox(height: 2),
                Text(
                  '${formatCurrencyAmount(transaction.price)} ${AppStrings.currency}',
                  style: AppFonts.bodyRegular,
                ),
              ],
            ),
            StatusBadge(status: transaction.status),
          ],
        ),
      ),
    );
  }
}
