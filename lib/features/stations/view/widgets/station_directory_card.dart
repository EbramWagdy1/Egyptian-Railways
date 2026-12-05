import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';
import 'package:flutter/material.dart';

class StationDirectoryCard extends StatelessWidget {
  const StationDirectoryCard({
    super.key,
    required this.stations,
    this.onStationTap,
  });

  final List<StationDirectoryModel> stations;
  final ValueChanged<StationDirectoryModel>? onStationTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: stations.isEmpty
            ? const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  AppStrings.noStationsFound,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.small,
                ),
              )
            : Column(
                children: [
                  for (int i = 0; i < stations.length; i++) ...[
                    _StationRow(
                      station: stations[i],
                      onTap: onStationTap == null
                          ? null
                          : () => onStationTap!(stations[i]),
                    ),
                    if (i < stations.length - 1)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.line,
                        indent: 14,
                        endIndent: 14,
                      ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow({
    required this.station,
    this.onTap,
  });

  final StationDirectoryModel station;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasTime = station.nearestTrainTime != null &&
        station.nearestTrainTime!.isNotEmpty;
    final trailingText = station.isLoadingNextDeparture
        ? '...'
        : (station.nearestTrainTime ?? '--:--');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    style: AppTextStyle.bodyBold.copyWith(fontSize: 15),
                  ),
                  if (station.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      station.subtitle,
                      style: AppTextStyle.caption,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (!station.isLoadingNextDeparture && !hasTime)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  AppStrings.noNearbyTrain,
                  style: AppTextStyle.caption,
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    trailingText,
                    style: AppTextStyle.sectionTitle.copyWith(
                      color: hasTime && !station.isLoadingNextDeparture
                          ? AppColors.ink
                          : AppColors.textHint,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasTime &&
                            !station.isLoadingNextDeparture &&
                            station.nearestTrainIsTomorrow
                        ? AppStrings.nearestTrainTomorrow
                        : AppStrings.nearestTrain,
                    style: AppTextStyle.micro,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
