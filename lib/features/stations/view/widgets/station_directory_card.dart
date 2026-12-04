import 'package:egyptianrailways/core/utils/app_colors.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/core/utils/app_text_style.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';
import 'package:flutter/material.dart';

class StationDirectoryCard extends StatelessWidget {
  const StationDirectoryCard({
    super.key,
    required this.stations,
  });

  final List<StationDirectoryModel> stations;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
                  _StationRow(station: stations[i]),
                  if (i < stations.length - 1)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.line,
                    ),
                ],
              ],
            ),
    );
  }
}

class _StationRow extends StatelessWidget {
  const _StationRow({required this.station});

  final StationDirectoryModel station;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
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
                const SizedBox(height: 2),
                Text(
                  station.cityAndAmenities,
                  style: AppTextStyle.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                station.nearestTrainTime,
                style: AppTextStyle.sectionTitle,
              ),
              const SizedBox(height: 2),
              const Text(
                AppStrings.nearestTrain,
                style: AppTextStyle.micro,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
