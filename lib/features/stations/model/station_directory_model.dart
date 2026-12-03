import 'package:egyptianrailways/core/utils/app_strings.dart';

enum StationFilterArea {
  all(AppStrings.areaAll),
  cairo(AppStrings.areaCairo),
  giza(AppStrings.areaGiza),
  upperEgypt(AppStrings.areaUpperEgypt),
  alexandria(AppStrings.areaAlexandria);

  const StationFilterArea(this.label);

  final String label;
}

class StationDirectoryModel {
  const StationDirectoryModel({
    required this.name,
    required this.shortName,
    required this.cityAndAmenities,
    required this.nearestTrainTime,
    required this.area,
  });

  final String name;
  final String shortName;
  final String cityAndAmenities;
  final String nearestTrainTime;
  final StationFilterArea area;
}
