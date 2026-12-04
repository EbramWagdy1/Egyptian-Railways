import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';

class StationsDummyData {
  StationsDummyData._();

  static const List<StationDirectoryModel> stations = [
    StationDirectoryModel(
      name: 'رمسيس',
      shortName: 'القاهرة',
      cityAndAmenities: 'القاهرة · مواقف · كافتيريا · مصلى',
      nearestTrainTime: '06:10',
      area: StationFilterArea.cairo,
    ),
    StationDirectoryModel(
      name: 'الجيزة',
      shortName: 'الجيزة',
      cityAndAmenities: 'الجيزة · مواقف · مصلى',
      nearestTrainTime: '12:35',
      area: StationFilterArea.giza,
    ),
    StationDirectoryModel(
      name: 'بني سويف',
      shortName: 'بني سويف',
      cityAndAmenities: 'بني سويف · كافتيريا · مصلى',
      nearestTrainTime: '10:42',
      area: StationFilterArea.upperEgypt,
    ),
    StationDirectoryModel(
      name: 'المنيا',
      shortName: 'المنيا',
      cityAndAmenities: 'المنيا · مواقف · كافتيريا',
      nearestTrainTime: '08:40',
      area: StationFilterArea.upperEgypt,
    ),
    StationDirectoryModel(
      name: 'أسيوط',
      shortName: 'أسيوط',
      cityAndAmenities: 'أسيوط · مواقف · كافتيريا · مصلى',
      nearestTrainTime: '07:05',
      area: StationFilterArea.upperEgypt,
    ),
    StationDirectoryModel(
      name: 'محطة مصر',
      shortName: 'الإسكندرية',
      cityAndAmenities: 'الإسكندرية · مواقف · كافتيريا · مصلى',
      nearestTrainTime: '09:15',
      area: StationFilterArea.alexandria,
    ),
  ];
}
