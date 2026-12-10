import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/core/widgets/custom_toggle_switch.dart';
import 'package:flutter/material.dart';

class SettingsRowItem {
  const SettingsRowItem({
    required this.title,
    this.titleColor,
    this.trailingValue,
    this.showChevron = false,
    this.toggleValue,
    this.onToggleChanged,
    this.onTap,
  });

  final String title;
  final Color? titleColor;
  final String? trailingValue;
  final bool showChevron;
  final bool? toggleValue;
  final ValueChanged<bool>? onToggleChanged;
  final VoidCallback? onTap;
}

class SettingsSectionCard extends StatelessWidget {
  const SettingsSectionCard({
    super.key,
    required this.sectionTitle,
    required this.items,
  });

  final String sectionTitle;
  final List<SettingsRowItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            sectionTitle,
            style: AppTextStyle.captionSemiBold.copyWith(
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 6),
          for (final item in items) _SettingsRow(item: item),
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({required this.item});

  final SettingsRowItem item;

  @override
  Widget build(BuildContext context) {
    final isToggle = item.toggleValue != null && item.onToggleChanged != null;

    return InkWell(
      onTap: isToggle
          ? () => item.onToggleChanged!(!item.toggleValue!)
          : item.onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              item.title,
              style: AppTextStyle.bodySemiBold.copyWith(
                color: item.titleColor ?? AppColors.ink,
              ),
            ),
            if (isToggle)
              CustomToggleSwitch(
                value: item.toggleValue!,
                onChanged: item.onToggleChanged!,
              )
            else if (item.trailingValue != null || item.showChevron)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.trailingValue != null)
                    Text(
                      item.trailingValue!,
                      style: AppTextStyle.caption,
                    ),
                  if (item.trailingValue != null && item.showChevron)
                    const SizedBox(width: 4),
                  if (item.showChevron)
                    Text(
                      AppL10n.chevron,
                      style: AppTextStyle.caption,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
