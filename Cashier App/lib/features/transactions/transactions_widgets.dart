import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/utils/formatters.dart';
import '../../data/models.dart';

class TransactionFilterBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const TransactionFilterBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['الكل', 'بانتظار', 'مفعّلة', 'ملغاة'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.softBlueBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final active = i == selectedIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onSelect(i),
              borderRadius: BorderRadius.circular(11),
              child: Container(
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? AppColors.navyDark : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active ? AppColors.white : AppColors.slateGray,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class TransactionRowTile extends StatelessWidget {
  final TicketTransactionModel item;
  final VoidCallback? onTap;

  const TransactionRowTile({
    super.key,
    required this.item,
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
                Text(item.ticketCode, style: AppFonts.bodyBold),
                const SizedBox(height: 2),
                Text(
                  '${item.timeStamp} · ${formatCurrencyAmount(item.price)} ${AppStrings.currency}',
                  style: AppFonts.bodyRegular,
                ),
              ],
            ),
            StatusBadge(status: item.status),
          ],
        ),
      ),
    );
  }
}
