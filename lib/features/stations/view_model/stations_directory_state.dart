import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';

class StationsDirectoryState {
  const StationsDirectoryState({
    this.stations = const [],
    this.selectedArea = StationFilterArea.all,
    this.query = '',
    this.isLoading = false,
    this.errorMessage,
  });

  final List<StationDirectoryModel> stations;
  final StationFilterArea selectedArea;
  final String query;
  final bool isLoading;
  final String? errorMessage;

  StationsDirectoryState copyWith({
    List<StationDirectoryModel>? stations,
    StationFilterArea? selectedArea,
    String? query,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return StationsDirectoryState(
      stations: stations ?? this.stations,
      selectedArea: selectedArea ?? this.selectedArea,
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
