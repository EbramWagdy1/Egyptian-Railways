import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/results/model/train_result_model.dart';

class ResultsRepository {
  const ResultsRepository({
    required this.apiClient,
    required this.homeRepository,
  });

  final ApiClient apiClient;
  final HomeRepository homeRepository;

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

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<String?> _resolveStationId(String? id, String stationName) async {
    if (id != null && id.isNotEmpty) return id;
    final stations = await homeRepository.getStations();
    final needle = stationName.trim();
    for (final s in stations) {
      if (s.shortName == needle ||
          s.displayName == needle ||
          s.displayName.contains(needle) ||
          needle.contains(s.shortName)) {
        return s.id;
      }
    }
    return null;
  }

  Future<List<TrainResultModel>> searchTrips({
    required String fromStation,
    required String toStation,
    required DateTime departureDate,
    DateTime? returnDate,
    bool isRoundTrip = false,
    String? fromStationId,
    String? toStationId,
    int passengerCount = 1,
  }) async {
    final resolvedFromId = await _resolveStationId(fromStationId, fromStation);
    final resolvedToId = await _resolveStationId(toStationId, toStation);

    final body = <String, dynamic>{
      'fromStationId': resolvedFromId ?? '',
      'toStationId': resolvedToId ?? '',
      'date': _formatDate(departureDate),
      'passengerCount': passengerCount,
      if (returnDate != null) 'returnDate': _formatDate(returnDate),
    };

    final response = await apiClient.dio.post(
      ApiEndpoint.postTravelTripsSearch,
      data: body,
    );
    final payload = _extractPayload(response);

    List<dynamic>? rawList;
    if (payload is List) {
      rawList = payload;
    } else if (payload is Map) {
      final map = Map<String, dynamic>.from(payload);
      final candidate = map['trips'] ?? map['items'] ?? map['results'];
      if (candidate is List) {
        rawList = candidate;
      }
    }

    if (rawList == null) return const [];
    return rawList
        .whereType<Map>()
        .map((e) => TrainResultModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> subscribeSeatAlert(String tripRunId) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postTicketsTripRunsByTripRunIdSeatAlerts(tripRunId),
    );
    _ensureSuccess(response);
  }

  Future<void> unsubscribeSeatAlert(String tripRunId) async {
    final response = await apiClient.dio.delete(
      ApiEndpoint.deleteTicketsTripRunsByTripRunIdSeatAlerts(tripRunId),
    );
    _ensureSuccess(response);
  }
}
