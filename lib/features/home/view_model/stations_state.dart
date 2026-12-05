import 'package:egyptianrailways/features/home/model/station_model.dart';

sealed class StationsState {
  const StationsState();
}

final class StationsInitial extends StationsState {
  const StationsInitial();
}

final class StationsLoading extends StationsState {
  const StationsLoading();
}

final class StationsLoaded extends StationsState {
  const StationsLoaded({required this.stations});

  final List<StationModel> stations;
}

final class StationsError extends StationsState {
  const StationsError({required this.message});

  final String message;
}
