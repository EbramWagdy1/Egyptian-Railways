import 'dart:async';

import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/features/stations/data/stations_repository.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';
import 'package:egyptianrailways/features/stations/view_model/stations_directory_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class StationsDirectoryCubit extends Cubit<StationsDirectoryState> {
  StationsDirectoryCubit({required this.repository})
      : super(const StationsDirectoryState(isLoading: true));

  final StationsDirectoryRepository repository;

  int _requestVersion = 0;
  Timer? _searchDebounce;

  Future<void> loadStations({
    StationFilterArea? area,
    String? query,
    bool forceRefresh = false,
  }) async {
    final version = ++_requestVersion;
    final targetArea = area ?? state.selectedArea;
    final targetQuery = query ?? state.query;

    if (forceRefresh) {
      repository.clearAllCache();
    }

    if (!forceRefresh) {
      final cachedStations = repository.getCachedStations(
        search: targetQuery,
        region: targetArea.apiValue,
      );
      if (cachedStations != null) {
        final hydrated = _hydrateStations(cachedStations);
        if (!isClosed) {
          emit(
            state.copyWith(
              stations: hydrated,
              selectedArea: targetArea,
              query: targetQuery,
              isLoading: false,
              clearError: true,
            ),
          );
        }
        await _loadNextDeparturesInBatches(
          hydrated,
          version,
          forceRefresh: false,
        );
        return;
      }
    }

    if (!isClosed) {
      emit(
        state.copyWith(
          selectedArea: targetArea,
          query: targetQuery,
          isLoading: true,
          clearError: true,
        ),
      );
    }

    try {
      final rawStations = await repository.getStations(
        search: targetQuery,
        region: targetArea.apiValue,
        forceRefresh: forceRefresh,
      );
      if (isClosed || version != _requestVersion) return;

      final hydrated = _hydrateStations(rawStations);

      emit(
        state.copyWith(
          stations: hydrated,
          isLoading: false,
          clearError: true,
        ),
      );

      await _loadNextDeparturesInBatches(
        hydrated,
        version,
        forceRefresh: forceRefresh,
      );
    } catch (error) {
      if (isClosed || version != _requestVersion) return;
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: ApiErrorHandler.parseError(error),
        ),
      );
    }
  }

  List<StationDirectoryModel> _hydrateStations(
    List<StationDirectoryModel> rawStations,
  ) {
    return rawStations.map((station) {
      final cached = repository.getCachedNearestDeparture(station.id);
      if (cached != null) {
        return station.copyWith(
          nearestTrainTime: cached.departure?.formattedTime,
          nearestTrainIsTomorrow: cached.isTomorrow,
          isLoadingNextDeparture: false,
        );
      }
      return station.copyWith(isLoadingNextDeparture: true);
    }).toList();
  }

  Future<void> _loadNextDeparturesInBatches(
    List<StationDirectoryModel> initialStations,
    int version, {
    required bool forceRefresh,
  }) async {
    final pendingIndices = <int>[];
    for (int i = 0; i < initialStations.length; i++) {
      if (initialStations[i].isLoadingNextDeparture) {
        pendingIndices.add(i);
      }
    }
    if (pendingIndices.isEmpty) return;

    var working = List<StationDirectoryModel>.from(initialStations);
    const batchSize = 5;

    for (int start = 0; start < pendingIndices.length; start += batchSize) {
      if (isClosed || version != _requestVersion) return;
      final end = (start + batchSize < pendingIndices.length)
          ? start + batchSize
          : pendingIndices.length;
      final batch = pendingIndices.sublist(start, end);

      final updates = await Future.wait(
        batch.map((index) async {
          final station = working[index];
          try {
            final nearest = await repository.getNearestDeparture(
              station.id,
              forceRefresh: forceRefresh,
            );
            return MapEntry(
              index,
              station.copyWith(
                nearestTrainTime: nearest.departure?.formattedTime,
                nearestTrainIsTomorrow: nearest.isTomorrow,
                isLoadingNextDeparture: false,
              ),
            );
          } catch (_) {
            return MapEntry(
              index,
              station.copyWith(
                clearNearestTrainTime: true,
                nearestTrainIsTomorrow: false,
                isLoadingNextDeparture: false,
              ),
            );
          }
        }),
      );

      if (isClosed || version != _requestVersion) return;
      working = List<StationDirectoryModel>.from(working);
      for (final entry in updates) {
        working[entry.key] = entry.value;
      }
      emit(state.copyWith(stations: working));
    }
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      loadStations(query: query);
    });
  }

  void onAreaChanged(StationFilterArea area) {
    _searchDebounce?.cancel();
    loadStations(area: area);
  }

  Future<void> refresh() => loadStations(forceRefresh: true);

  bool shouldOpenTomorrowTab(String stationId) =>
      repository.getCachedNearestDeparture(stationId)?.fromTomorrowFallback ==
      true;

  Future<List<StationDepartureModel>> getNextDepartures(
    String stationId, {
    bool forceRefresh = false,
  }) =>
      repository.getNextDepartures(stationId, forceRefresh: forceRefresh);

  Future<List<StationDepartureModel>> getDeparturesByDate({
    required String stationId,
    required DateTime date,
  }) =>
      repository.getDeparturesByDate(stationId: stationId, date: date);

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
