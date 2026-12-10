import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';

class LiveTrackingDummyData {
  LiveTrackingDummyData._();

  static LiveTrackingModel get sampleTracking => LiveTrackingModel(
        trainNumber: '971',
        isOnTime: true,
        statusLabel: AppStrings.onTime,
        nextStationName: AppL10n.localizeStation('بني سويف'),
        nextStationTime: '10:42',
        nextStationEta: AppStrings.afterMinutes(18),
        progress: 0.62,
        remainingDistanceLabel: AppStrings.distanceKm(71),
        expectedArrivalTime: '13:05',
        currentSpeedLabel: AppStrings.speedKmh(92),
        stations: [
          TrackingStationModel(
            name: AppL10n.localizeStation('أسيوط'),
            timeLabel: '07:05 · ${AppStrings.leftStation}',
            status: TrackingStationStatus.passed,
          ),
          TrackingStationModel(
            name: AppL10n.localizeStation('المنيا'),
            timeLabel: '08:40 · ${AppStrings.leftStation}',
            status: TrackingStationStatus.passed,
          ),
          TrackingStationModel(
            name: AppL10n.localizeStation('بني سويف'),
            timeLabel: '10:42 · ${AppStrings.platformNumber('2')}',
            status: TrackingStationStatus.current,
          ),
          TrackingStationModel(
            name: AppL10n.localizeStation('الجيزة'),
            timeLabel: '12:35',
            status: TrackingStationStatus.upcoming,
          ),
          TrackingStationModel(
            name: AppL10n.localizeStation('القاهرة'),
            timeLabel: '13:05 · ${AppStrings.platformNumber('6')}',
            status: TrackingStationStatus.upcoming,
          ),
        ],
      );
}
