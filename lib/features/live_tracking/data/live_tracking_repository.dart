import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/live_tracking/model/live_tracking_model.dart';

class LiveTrackingRepository {
  LiveTrackingRepository({required this.apiClient});

  final ApiClient apiClient;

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

  Future<LiveTrackingModel> getTripTracking(
    String tripRunId, {
    String fallbackTrainNumber = '',
  }) async {
    final response = await apiClient.dio.get(
      ApiEndpoint.tripRunsByTripRunIdTracking(tripRunId),
    );
    final map = _ensureSuccess(response);
    final payload = map.containsKey('data') ? map['data'] : response.data;
    if (payload is! Map) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    return LiveTrackingModel.fromJson(
      Map<String, dynamic>.from(payload),
      fallbackTripRunId: tripRunId,
      fallbackTrainNumber: fallbackTrainNumber,
    );
  }

  Future<void> sendLocationUpdate({
    required String tripRunId,
    required double latitude,
    required double longitude,
    double? speedKmh,
    double? accuracyMeters,
    required bool isContinuous,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postTripRunsByTripRunIdTrackingLocation(tripRunId),
      data: {
        'latitude': latitude,
        'longitude': longitude,
        if (speedKmh != null) 'speedKmh': speedKmh,
        if (accuracyMeters != null) 'accuracyMeters': accuracyMeters,
        'mode': isContinuous ? 'continuous' : 'once',
        'recordedAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
    _ensureSuccess(response);
  }

  Future<void> sendManualReport({
    required String tripRunId,
    String? stationId,
    String? stationName,
    required String status,
    int? delayMinutes,
    String? note,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postTripRunsByTripRunIdTrackingReport(tripRunId),
      data: {
        if (stationId != null && stationId.isNotEmpty) 'stationId': stationId,
        if (stationName != null && stationName.isNotEmpty)
          'stationName': stationName,
        'status': status,
        if (delayMinutes != null) 'delayMinutes': delayMinutes,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'reportedAt': DateTime.now().toUtc().toIso8601String(),
      },
    );
    _ensureSuccess(response);
  }
}
