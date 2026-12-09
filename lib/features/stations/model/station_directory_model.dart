import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';

enum StationFilterArea {
  all(null),
  cairo('Cairo'),
  delta('Delta'),
  upperEgypt('UpperEgypt');

  const StationFilterArea(this.apiValue);

  final String? apiValue;

  String get label {
    switch (this) {
      case StationFilterArea.all:
        return AppStrings.areaAll;
      case StationFilterArea.cairo:
        return AppStrings.areaCairo;
      case StationFilterArea.delta:
        return AppStrings.areaDelta;
      case StationFilterArea.upperEgypt:
        return AppStrings.areaUpperEgypt;
    }
  }

  static StationFilterArea fromApiRegion(String? region) {
    final normalized = (region ?? '').trim().toLowerCase();
    if (normalized.contains('cairo') || normalized.contains('القاهرة')) {
      return StationFilterArea.cairo;
    }
    if (normalized.contains('upper') || normalized.contains('الصعيد')) {
      return StationFilterArea.upperEgypt;
    }
    if (normalized.contains('delta') || normalized.contains('الدلتا')) {
      return StationFilterArea.delta;
    }
    return StationFilterArea.all;
  }
}

class StationDirectoryModel {
  const StationDirectoryModel({
    required this.id,
    required this.code,
    required this.nameAr,
    required this.nameEn,
    required this.region,
    required this.hasService,
    required this.area,
    this.nearestTrainTime,
    this.nearestTrainIsTomorrow = false,
    this.isLoadingNextDeparture = false,
  });

  final String id;
  final String code;
  final String nameAr;
  final String nameEn;
  final String region;
  final bool hasService;
  final StationFilterArea area;
  final String? nearestTrainTime;
  final bool nearestTrainIsTomorrow;
  final bool isLoadingNextDeparture;

  String get name => AppL10n.isArabic
      ? (nameAr.isNotEmpty ? nameAr : nameEn)
      : (nameEn.isNotEmpty ? nameEn : nameAr);

  String get subtitle {
    final areaLabel = area != StationFilterArea.all ? area.label : region;
    final parts = <String>[
      if (areaLabel.trim().isNotEmpty) areaLabel.trim(),
      if (code.trim().isNotEmpty) code.trim(),
      if (hasService) AppStrings.serviceAvailable,
    ];
    return parts.join(' · ');
  }

  factory StationDirectoryModel.fromJson(Map<String, dynamic> json) {
    final nameAr = (json['nameAr'] ?? '').toString().trim();
    final nameEn = (json['nameEn'] ?? '').toString().trim();
    final region = (json['region'] ?? '').toString().trim();

    return StationDirectoryModel(
      id: (json['id'] ?? '').toString(),
      code: (json['code'] ?? '').toString().trim(),
      nameAr: nameAr.isNotEmpty ? nameAr : nameEn,
      nameEn: nameEn,
      region: region,
      hasService: json['hasService'] == true,
      area: StationFilterArea.fromApiRegion(region),
    );
  }

  StationDirectoryModel copyWith({
    String? nearestTrainTime,
    bool? nearestTrainIsTomorrow,
    bool? isLoadingNextDeparture,
    bool clearNearestTrainTime = false,
  }) {
    return StationDirectoryModel(
      id: id,
      code: code,
      nameAr: nameAr,
      nameEn: nameEn,
      region: region,
      hasService: hasService,
      area: area,
      nearestTrainTime: clearNearestTrainTime
          ? null
          : (nearestTrainTime ?? this.nearestTrainTime),
      nearestTrainIsTomorrow:
          nearestTrainIsTomorrow ?? this.nearestTrainIsTomorrow,
      isLoadingNextDeparture:
          isLoadingNextDeparture ?? this.isLoadingNextDeparture,
    );
  }
}

class StationNearestDeparture {
  const StationNearestDeparture({
    this.departure,
    this.isTomorrow = false,
    this.fromTomorrowFallback = false,
  });

  final StationDepartureModel? departure;
  final bool isTomorrow;
  final bool fromTomorrowFallback;
}

class StationDepartureModel {
  const StationDepartureModel({
    required this.trainNumber,
    required this.departureTime,
    required this.destination,
  });

  final String trainNumber;
  final DateTime? departureTime;
  final String destination;

  String get formattedTime {
    final dt = departureTime?.toLocal();
    if (dt == null) return '--:--';
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  factory StationDepartureModel.fromJson(Map<String, dynamic> json) {
    final rawTime = json['departureTime']?.toString();
    return StationDepartureModel(
      trainNumber: (json['trainNumber'] ?? '').toString().trim(),
      departureTime: rawTime == null ? null : DateTime.tryParse(rawTime),
      destination: (json['destination'] ?? '').toString().trim(),
    );
  }
}
