import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/account/model/complaint_model.dart';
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

  Future<void> sendManualReport({
    required String tripRunId,
    String? ticketId,
    String? trainNumber,
    String? stationId,
    String? stationName,
    required String status,
    int? delayMinutes,
    String? note,
  }) async {
    final statusLabel = switch (status) {
      'on_time' => 'في الميعاد',
      'delayed' =>
        delayMinutes != null ? 'متأخر $delayMinutes دقيقة' : 'متأخر',
      'stopped' => 'متوقف',
      _ => status,
    };

    final parts = <String>[
      if (trainNumber != null && trainNumber.trim().isNotEmpty)
        'بلاغ تتبع قطار $trainNumber'
      else
        'بلاغ تتبع رحلة ($tripRunId)',
      if (stationName != null && stationName.trim().isNotEmpty)
        'المحطة: ${stationName.trim()}',
      'الحالة: $statusLabel',
      if (note != null && note.trim().isNotEmpty) 'ملاحظة: ${note.trim()}',
    ];

    final request = SubmitComplaintRequest(
      ticketId: ticketId,
      type: 'Complaint',
      message: parts.join(' - '),
    );

    final response = await apiClient.dio.post(
      ApiEndpoint.postSupportComplaints,
      data: request.toJson(),
    );
    _ensureSuccess(response);
  }
}
