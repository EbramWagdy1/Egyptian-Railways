import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/stations/model/station_directory_model.dart';

class StationsDirectoryRepository {
  StationsDirectoryRepository({required this.apiClient});

  final ApiClient apiClient;

  final Map<String, List<StationDirectoryModel>> _stationsCache = {};
  final Map<String, List<StationDepartureModel>> _nextDeparturesCache = {};
  final Map<String, StationNearestDeparture> _nearestDepartureCache = {};

  String _stationsCacheKey({String? search, String? region}) {
    final normalizedRegion = (region ?? '').trim().toLowerCase();
    final normalizedSearch = (search ?? '').trim().toLowerCase();
    return '$normalizedRegion|$normalizedSearch';
  }

  List<StationDirectoryModel>? getCachedStations({
    String? search,
    String? region,
  }) =>
      _stationsCache[_stationsCacheKey(search: search, region: region)];

  List<StationDepartureModel>? getCachedNextDepartures(String stationId) =>
      _nextDeparturesCache[stationId];

  StationNearestDeparture? getCachedNearestDeparture(String stationId) =>
      _nearestDepartureCache[stationId];

  void clearNextDeparturesCache() {
    _nextDeparturesCache.clear();
    _nearestDepartureCache.clear();
  }

  void clearAllCache() {
    _stationsCache.clear();
    _nextDeparturesCache.clear();
    _nearestDepartureCache.clear();
  }

  Map<String, dynamic> _ensureSuccess(Response<dynamic> response) {
    final data = response.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['isSuccess'] == false) {
        final msg = ApiErrorHandler.extractServerMessage(map) ??
            AppStrings.unexpectedError;
        throw ApiException(message: msg, statusCode: response.statusCode);
      }
      return map;
    }
    return const {};
  }

  Future<List<StationDirectoryModel>> getStations({
    String? search,
    String? region,
    bool forceRefresh = false,
  }) async {
    final key = _stationsCacheKey(search: search, region: region);
    if (!forceRefresh && _stationsCache.containsKey(key)) {
      return _stationsCache[key]!;
    }

    final params = <String, dynamic>{};
    final trimmedSearch = search?.trim() ?? '';
    if (trimmedSearch.isNotEmpty) {
      params['search'] = trimmedSearch;
    }
    final trimmedRegion = region?.trim() ?? '';
    if (trimmedRegion.isNotEmpty) {
      params['region'] = trimmedRegion;
    }

    final response = await apiClient.dio.get(
      ApiEndpoint.travelStations,
      queryParameters: params.isEmpty ? null : params,
    );
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! List) return const [];
    final stations = data
        .whereType<Map>()
        .map((e) => StationDirectoryModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _stationsCache[key] = stations;
    return stations;
  }

  Future<List<StationDepartureModel>> getNextDepartures(
    String stationId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _nextDeparturesCache.containsKey(stationId)) {
      return _nextDeparturesCache[stationId]!;
    }
    final response = await apiClient.dio.get(
      ApiEndpoint.travelStationsByStationIdNextDepartures(stationId),
    );
    final departures = _parseDepartures(response);
    _nextDeparturesCache[stationId] = departures;
    return departures;
  }

  Future<StationNearestDeparture> getNearestDeparture(
    String stationId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _nearestDepartureCache.containsKey(stationId)) {
      return _nearestDepartureCache[stationId]!;
    }

    final nextList = await getNextDepartures(
      stationId,
      forceRefresh: forceRefresh,
    );

    if (nextList.isNotEmpty) {
      final first = nextList.first;
      final depLocal = first.departureTime?.toLocal();
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final tomorrowStart = todayStart.add(const Duration(days: 1));
      final isTomorrow = depLocal != null && !depLocal.isBefore(tomorrowStart);
      final result = StationNearestDeparture(
        departure: first,
        isTomorrow: isTomorrow,
        fromTomorrowFallback: false,
      );
      _nearestDepartureCache[stationId] = result;
      return result;
    }

    final tomorrow = DateTime.now().add(const Duration(days: 1));
    final tomorrowList = await getDeparturesByDate(
      stationId: stationId,
      date: tomorrow,
    );

    final result = tomorrowList.isNotEmpty
        ? StationNearestDeparture(
            departure: tomorrowList.first,
            isTomorrow: true,
            fromTomorrowFallback: true,
          )
        : const StationNearestDeparture();
    _nearestDepartureCache[stationId] = result;
    return result;
  }

  Future<List<StationDepartureModel>> getDeparturesByDate({
    required String stationId,
    required DateTime date,
  }) async {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final formattedDate = '$year-$month-$day';

    final response = await apiClient.dio.get(
      ApiEndpoint.travelStationsByStationIdDepartures(stationId),
      queryParameters: {'date': formattedDate},
    );
    return _parseDepartures(response);
  }

  List<StationDepartureModel> _parseDepartures(Response<dynamic> response) {
    final map = _ensureSuccess(response);
    final data = map['data'];
    if (data is! List) return const [];
    final departures = data
        .whereType<Map>()
        .map((e) => StationDepartureModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    departures.sort((a, b) {
      if (a.departureTime == null && b.departureTime == null) return 0;
      if (a.departureTime == null) return 1;
      if (b.departureTime == null) return -1;
      return a.departureTime!.compareTo(b.departureTime!);
    });
    return departures;
  }
}
