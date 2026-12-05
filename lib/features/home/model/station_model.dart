import 'package:egyptianrailways/core/utils/app_strings.dart';

enum StationArea {
  all(AppStrings.areaAll),
  cairo(AppStrings.areaCairo),
  upperEgypt(AppStrings.areaUpperEgypt),
  delta(AppStrings.areaDelta);

  const StationArea(this.label);

  final String label;

  static StationArea fromString(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    if (normalized.contains('cairo') || normalized.contains('القاهرة')) {
      return StationArea.cairo;
    }
    if (normalized.contains('upper') || normalized.contains('الصعيد')) {
      return StationArea.upperEgypt;
    }
    if (normalized.contains('delta') || normalized.contains('الدلتا')) {
      return StationArea.delta;
    }
    return StationArea.all;
  }
}

class StationModel {
  const StationModel({
    this.id = '',
    required this.displayName,
    required this.shortName,
    required this.governorate,
    required this.area,
  });

  final String id;
  final String displayName;
  final String shortName;
  final String governorate;
  final StationArea area;

  static String _toShortName(String nameAr) {
    var s = nameAr.trim();
    if (s.startsWith('محطة قطارات صعيد مصر بمنطقة ')) {
      s = s.replaceFirst('محطة قطارات صعيد مصر بمنطقة ', '');
    } else if (s.startsWith('محطة ')) {
      s = s.replaceFirst('محطة ', '');
    }
    return s.trim();
  }

  factory StationModel.fromJson(Map<String, dynamic> json) {
    final nameAr =
        (json['nameAr'] ?? json['displayName'] ?? json['name'] ?? '').toString();
    final explicitShort = (json['shortName'] ?? json['city'])?.toString().trim();
    final shortName = (explicitShort != null && explicitShort.isNotEmpty)
        ? explicitShort
        : _toShortName(nameAr);
    final governorate =
        (json['governorate'] ?? json['governorateName'] ?? '').toString();
    final areaRaw = (json['area'] ?? json['region'])?.toString();

    return StationModel(
      id: (json['id'] ?? json['stationId'] ?? '').toString(),
      displayName: nameAr,
      shortName: shortName,
      governorate: governorate,
      area: StationArea.fromString(areaRaw),
    );
  }
}
