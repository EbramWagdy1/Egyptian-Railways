import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:flutter/material.dart';

class CustomPickerField extends StatelessWidget {
  const CustomPickerField({
    super.key,
    this.label,
    required this.value,
    this.isPlaceholder = false,
    this.onTap,
  });

  final String? label;
  final String value;
  final bool isPlaceholder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final picker = Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              Text(
                value,
                style: isPlaceholder
                    ? AppTextStyle.hint
                    : AppTextStyle.bodySemiBold,
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.chevron_left_rounded,
                size: 18,
                color: AppColors.ink,
              ),
            ],
          ),
        ),
      ),
    );

    if (label == null) return picker;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label!,
          style: AppTextStyle.label,
        ),
        const SizedBox(height: 6),
        picker,
      ],
    );
  }
}
