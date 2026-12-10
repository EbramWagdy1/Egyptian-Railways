import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';
import 'package:flutter/material.dart';

class StationsFilterChips extends StatelessWidget {
  const StationsFilterChips({
    super.key,
    required this.selectedArea,
    required this.onAreaChanged,
  });

  final StationFilterArea selectedArea;
  final ValueChanged<StationFilterArea> onAreaChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (int i = 0; i < StationFilterArea.values.length; i++) ...[
            _AreaChip(
              label: StationFilterArea.values[i].label,
              isSelected: selectedArea == StationFilterArea.values[i],
              onTap: () => onAreaChanged(StationFilterArea.values[i]),
            ),
            if (i < StationFilterArea.values.length - 1)
              const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

class _AreaChip extends StatelessWidget {
  const _AreaChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.ink : AppColors.card,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: AppTextStyle.captionSemiBold.copyWith(
            color: isSelected ? AppColors.textOnDark : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
