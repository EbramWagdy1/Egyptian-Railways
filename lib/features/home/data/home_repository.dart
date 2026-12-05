import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/database/cache/cache_helper.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/home/model/home_trip_model.dart';
import 'package:egyptianrailways/features/home/model/station_model.dart';

class HomeRepository {
  HomeRepository({
    required this.apiClient,
    required this.cacheHelper,
  });

  static const String _cachedUserNameKey = 'cached_user_name';

  final ApiClient apiClient;
  final CacheHelper cacheHelper;

  List<StationModel>? _cachedStations;

  List<StationModel>? get cachedStations => _cachedStations;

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

  dynamic _extractPayload(Response<dynamic> response) {
    final map = _ensureSuccess(response);
    return map.containsKey('data') ? map['data'] : response.data;
  }

  String? getCachedUserName() {
    final cached = cacheHelper.getDataString(key: _cachedUserNameKey);
    if (cached == null || cached.trim().isEmpty) return null;
    return cached.trim();
  }

  Future<String?> getCurrentUserName() async {
    final response = await apiClient.dio.get(ApiEndpoint.accountsMe);
    final payload = _extractPayload(response);
    if (payload is! Map) return null;
    final map = Map<String, dynamic>.from(payload);
    final rawName =
        (map['fullName'] ?? map['firstName'] ?? map['userName'] ?? map['name'])
            ?.toString()
            .trim();
    if (rawName == null || rawName.isEmpty) return null;
    await cacheHelper.saveData(key: _cachedUserNameKey, value: rawName);
    return rawName;
  }

  Future<HomeDashboardModel> getHomeData() async {
    final response = await apiClient.dio.get(ApiEndpoint.travelHome);
    final payload = _extractPayload(response);
    if (payload is Map) {
      return HomeDashboardModel.fromJson(Map<String, dynamic>.from(payload));
    }
    return const HomeDashboardModel();
  }

  Future<List<FrequentRouteModel>> getFrequentTrips() async {
    final response = await apiClient.dio.get(ApiEndpoint.travelMeFrequentTrips);
    final payload = _extractPayload(response);
    if (payload is! List) return const [];
    return payload
        .whereType<Map>()
        .map((e) => FrequentRouteModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<QuickBookModel?> getQuickBook() async {
    final response = await apiClient.dio.get(ApiEndpoint.travelMeQuickBook);
    final payload = _extractPayload(response);
    if (payload is! Map) return null;
    return QuickBookModel.fromJson(Map<String, dynamic>.from(payload));
  }

  Future<List<StationModel>> getStations({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        _cachedStations != null &&
        _cachedStations!.isNotEmpty) {
      return _cachedStations!;
    }
    final response = await apiClient.dio.get(ApiEndpoint.travelStations);
    final payload = _extractPayload(response);
    if (payload is! List) return const [];
    final stations = payload
        .whereType<Map>()
        .map((e) => StationModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    _cachedStations = stations;
    return stations;
  }
}
