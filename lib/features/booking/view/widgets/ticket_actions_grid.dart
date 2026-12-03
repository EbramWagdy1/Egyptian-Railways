import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class TicketActionsGrid extends StatelessWidget {
  const TicketActionsGrid({
    super.key,
    this.onSaveTap,
    this.onShareTap,
    this.onEditTap,
    this.onCancelTap,
  });

  final VoidCallback? onSaveTap;
  final VoidCallback? onShareTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onCancelTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                label: AppStrings.saveOnPhone,
                onTap: onSaveTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                label: AppStrings.share,
                onTap: onShareTap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _ActionTile(
                label: AppStrings.edit,
                onTap: onEditTap,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ActionTile(
                label: AppStrings.cancel,
                textColor: AppColors.primary,
                onTap: onCancelTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.label,
    this.textColor = AppColors.ink,
    this.onTap,
  });

  final String label;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 46,
            child: Center(
              child: Text(
                label,
                style: AppTextStyle.bodyBold.copyWith(color: textColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
