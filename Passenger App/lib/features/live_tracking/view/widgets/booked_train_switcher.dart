import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';
import 'package:flutter/material.dart';

class BookedTrainSwitcher extends StatelessWidget {
  const BookedTrainSwitcher({
    super.key,
    required this.trains,
    required this.selectedTripRunId,
    required this.onSelectTrain,
  });

  final List<TrackableTrainModel> trains;
  final String? selectedTripRunId;
  final ValueChanged<String> onSelectTrain;

  @override
  Widget build(BuildContext context) {
    if (trains.length <= 1) return const SizedBox.shrink();

    return SizedBox(
      height: 62,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: trains.length,
        // ignore: unnecessary_underscores
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final train = trains[index];
          final isSelected = train.tripRunId == selectedTripRunId;

          return Material(
            color: isSelected ? AppColors.darkCard : AppColors.card,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => onSelectTrain(train.tripRunId),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.darkCard : AppColors.line,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.train_rounded,
                          size: 15,
                          color: isSelected
                              ? AppColors.textOnDark
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          AppStrings.trainNumber(train.trainNumber),
                          style: AppTextStyle.captionBold.copyWith(
                            color: isSelected
                                ? AppColors.textOnDark
                                : AppColors.textPrimary,
                          ),
                        ),
                        if (train.timeLabel.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Text(
                            '· ${train.timeLabel}',
                            style: AppTextStyle.micro.copyWith(
                              color: isSelected
                                  ? AppColors.textOnDarkMuted
                                  : AppColors.textMuted,
                            ),
                          ),
                        ],
                        if (train.isLikelyOnTrain) ...[
                          const SizedBox(width: 6),
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      train.routeLabel,
                      style: AppTextStyle.micro.copyWith(
                        color: isSelected
                            ? AppColors.textOnDarkMuted
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
