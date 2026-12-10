import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';
import 'package:flutter/material.dart';

class CoachSeatMap extends StatelessWidget {
  const CoachSeatMap({
    super.key,
    required this.seats,
    required this.selectedSeat,
    required this.onSeatTap,
  });

  final List<SeatModel> seats;
  final int? selectedSeat;
  final ValueChanged<int> onSeatTap;

  @override
  Widget build(BuildContext context) {
    final rowCount = (seats.length / 4).ceil();
    final availableCount = seats.where((s) => !s.isBooked).length;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.windowSeat,
                style: AppTextStyle.tiny.copyWith(color: const Color(0xFF3E6FA8)),
              ),
              Text(
                AppStrings.coachFrontAvailable(availableCount),
                style: AppTextStyle.micro.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                AppStrings.windowSeat,
                style: AppTextStyle.tiny.copyWith(color: const Color(0xFF3E6FA8)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, thickness: 1, color: AppColors.line),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: rowCount,
              separatorBuilder: (_, _) => const SizedBox(height: 7),
              itemBuilder: (context, rowIndex) {
                final base = rowIndex * 4;
                SeatModel? seatAt(int offset) {
                  final idx = base + offset;
                  return idx < seats.length ? seats[idx] : null;
                }

                return Row(
                  children: [
                    Expanded(
                      child: _SeatTile(
                        seat: seatAt(0),
                        isSelected: seatAt(0)?.number == selectedSeat,
                        onTap: onSeatTap,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _SeatTile(
                        seat: seatAt(1),
                        isSelected: seatAt(1)?.number == selectedSeat,
                        onTap: onSeatTap,
                      ),
                    ),
                    const SizedBox(
                      width: 24,
                      height: 40,
                      child: Center(child: _AisleDash()),
                    ),
                    Expanded(
                      child: _SeatTile(
                        seat: seatAt(2),
                        isSelected: seatAt(2)?.number == selectedSeat,
                        onTap: onSeatTap,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _SeatTile(
                        seat: seatAt(3),
                        isSelected: seatAt(3)?.number == selectedSeat,
                        onTap: onSeatTap,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AisleDash extends StatelessWidget {
  const _AisleDash();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        3,
        (_) => Container(
          width: 1.5,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.line,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({
    required this.seat,
    required this.isSelected,
    required this.onTap,
  });

  final SeatModel? seat;
  final bool isSelected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    if (seat == null) {
      return const SizedBox(height: 40);
    }

    final model = seat!;
    final Color bodyColor;
    final Color borderColor;
    final Color armColor;
    final Color textColor;

    if (isSelected) {
      bodyColor = AppColors.primary;
      borderColor = AppColors.primary;
      armColor = AppColors.primary.withValues(alpha: 0.75);
      textColor = AppColors.textOnDark;
    } else if (model.isBooked) {
      bodyColor = AppColors.line;
      borderColor = AppColors.line;
      armColor = AppColors.textMuted.withValues(alpha: 0.35);
      textColor = AppColors.textMuted;
    } else {
      bodyColor = AppColors.card;
      borderColor = AppColors.line;
      armColor = AppColors.line;
      textColor = AppColors.ink;
    }

    return GestureDetector(
      onTap: model.isBooked ? null : () => onTap(model.number),
      child: SizedBox(
        height: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Top headrest / backrest curve
            Positioned(
              top: 0,
              left: 8,
              right: 8,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                height: 6,
                decoration: BoxDecoration(
                  color: armColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ),
            ),
            // Left & right armrests + seat body
            Positioned(
              top: 4,
              bottom: 0,
              left: 0,
              right: 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Right armrest (in RTL)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: armColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  // Seat cushion body
                  Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: bodyColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: borderColor, width: 1.2),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        '${model.number}',
                        style: AppTextStyle.micro.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w600,
                          color: textColor,
                          decoration: model.isBooked
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
                  // Left armrest (in RTL)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 5,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: armColor,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
