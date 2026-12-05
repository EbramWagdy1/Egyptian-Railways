import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/home/view_model/stations_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StationsCubit extends Cubit<StationsState> {
  StationsCubit(this._repository) : super(const StationsInitial());

  final HomeRepository _repository;

  Future<void> loadStations({bool forceRefresh = false}) async {
    if (isClosed) return;
    final cached = _repository.cachedStations;
    if (!forceRefresh && cached != null && cached.isNotEmpty) {
      emit(StationsLoaded(stations: cached));
      return;
    }

    emit(const StationsLoading());
    try {
      final stations =
          await _repository.getStations(forceRefresh: forceRefresh);
      if (!isClosed) {
        emit(StationsLoaded(stations: stations));
      }
    } catch (error) {
      if (!isClosed) {
        emit(StationsError(message: ApiErrorHandler.parseError(error)));
      }
    }
  }
}
