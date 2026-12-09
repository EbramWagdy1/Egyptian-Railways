import 'package:egyptianrailways/core/localization/app_l10n.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';

enum StationArea {
  all,
  cairo,
  upperEgypt,
  delta;

  String get label {
    switch (this) {
      case StationArea.all:
        return AppStrings.areaAll;
      case StationArea.cairo:
        return AppStrings.areaCairo;
      case StationArea.upperEgypt:
        return AppStrings.areaUpperEgypt;
      case StationArea.delta:
        return AppStrings.areaDelta;
    }
  }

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
    required this.displayNameAr,
    this.displayNameEn = '',
    required this.shortNameAr,
    this.shortNameEn = '',
    required this.governorateAr,
    this.governorateEn = '',
    required this.area,
  });

  final String id;
  final String displayNameAr;
  final String displayNameEn;
  final String shortNameAr;
  final String shortNameEn;
  final String governorateAr;
  final String governorateEn;
  final StationArea area;

  String get displayName => AppL10n.isArabic
      ? (displayNameAr.isNotEmpty ? displayNameAr : displayNameEn)
      : (displayNameEn.isNotEmpty ? displayNameEn : displayNameAr);

  String get shortName => AppL10n.isArabic
      ? (shortNameAr.isNotEmpty ? shortNameAr : shortNameEn)
      : (shortNameEn.isNotEmpty ? shortNameEn : shortNameAr);

  String get governorate {
    if (AppL10n.isArabic) return governorateAr;
    if (governorateEn.isNotEmpty) return governorateEn;
    if (area != StationArea.all) return area.label;
    return governorateAr;
  }

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return displayNameAr.toLowerCase().contains(q) ||
        displayNameEn.toLowerCase().contains(q) ||
        shortNameAr.toLowerCase().contains(q) ||
        shortNameEn.toLowerCase().contains(q) ||
        governorateAr.toLowerCase().contains(q) ||
        governorateEn.toLowerCase().contains(q);
  }

  bool matchesStationName(String needle) {
    final n = needle.trim().toLowerCase();
    if (n.isEmpty) return false;
    final candidates = [
      shortNameAr,
      displayNameAr,
      shortNameEn,
      displayNameEn,
    ];
    for (final raw in candidates) {
      final c = raw.trim().toLowerCase();
      if (c.isEmpty) continue;
      if (c == n || c.contains(n) || n.contains(c)) {
        return true;
      }
    }
    return false;
  }

  static String _toShortName(String nameAr) {
    var s = nameAr.trim();
    if (s.startsWith('محطة قطارات صعيد مصر بمنطقة ')) {
      s = s.replaceFirst('محطة قطارات صعيد مصر بمنطقة ', '');
    } else if (s.startsWith('محطة ')) {
      s = s.replaceFirst('محطة ', '');
    }
    return s.trim();
  }

  static String _toShortNameEn(String nameEn) {
    var s = nameEn.trim();
    final lower = s.toLowerCase();
    if (lower == 'upper egypt railway station') {
      return 'Bashtil';
    }
    if (lower.endsWith(' railway station')) {
      s = s.substring(0, s.length - ' railway station'.length).trim();
    } else if (lower.endsWith(' station')) {
      s = s.substring(0, s.length - ' station'.length).trim();
    }
    return s;
  }

  factory StationModel.fromJson(Map<String, dynamic> json) {
    final nameAr =
        (json['nameAr'] ?? json['displayName'] ?? json['name'] ?? '')
            .toString()
            .trim();
    final nameEn = (json['nameEn'] ?? '').toString().trim();
    final explicitShort =
        (json['shortName'] ?? json['city'])?.toString().trim();
    final explicitShortEn = (json['shortNameEn'])?.toString().trim();
    final shortNameAr = (explicitShort != null && explicitShort.isNotEmpty)
        ? explicitShort
        : _toShortName(nameAr);
    final shortNameEn = (explicitShortEn != null && explicitShortEn.isNotEmpty)
        ? explicitShortEn
        : _toShortNameEn(nameEn);
    final governorateAr =
        (json['governorate'] ?? json['governorateName'] ?? '').toString();
    final governorateEn =
        (json['governorateEn'] ?? json['governorateNameEn'] ?? '').toString();
    final areaRaw = (json['area'] ?? json['region'])?.toString();

    return StationModel(
      id: (json['id'] ?? json['stationId'] ?? '').toString(),
      displayNameAr: nameAr,
      displayNameEn: nameEn,
      shortNameAr: shortNameAr,
      shortNameEn: shortNameEn,
      governorateAr: governorateAr,
      governorateEn: governorateEn,
      area: StationArea.fromString(areaRaw),
    );
  }
}
