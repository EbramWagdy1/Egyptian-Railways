import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/booking/model/booking_models.dart';
import 'package:egyptianrailways/features/home/data/home_repository.dart';
import 'package:egyptianrailways/features/seat_selection/model/seat_selection_model.dart';

class SeatSelectionRepository {
  SeatSelectionRepository({
    required this.apiClient,
    required this.homeRepository,
  });

  final ApiClient apiClient;
  final HomeRepository homeRepository;
  BookingTermsModel? _cachedTerms;

  Map<String, dynamic> _ensureSuccess(Response<dynamic> response) {
    final data = response.data;
    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      if (map['isSuccess'] == false || map['IsSuccess'] == false) {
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
    return map.containsKey('data')
        ? map['data']
        : (map.containsKey('Data') ? map['Data'] : response.data);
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

  Future<List<CarriageModel>> getCarriages({
    required String tripRunId,
    required String fromStation,
    required String toStation,
    String? fromStationId,
    String? toStationId,
  }) async {
    final resolvedFrom = await _resolveStationId(fromStationId, fromStation);
    final resolvedTo = await _resolveStationId(toStationId, toStation);

    final response = await apiClient.dio.get(
      ApiEndpoint.travelTripRunsByTripRunIdCarriages(tripRunId),
      queryParameters: {
        'from': resolvedFrom ?? '',
        'to': resolvedTo ?? '',
      },
    );

    final payload = _extractPayload(response);
    if (payload is! List) return const [];
    return payload
        .whereType<Map>()
        .map((e) => CarriageModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<List<SeatModel>> getCarriageSeats({
    required String tripRunId,
    required int carriageNumber,
    required String fromStation,
    required String toStation,
    String? fromStationId,
    String? toStationId,
  }) async {
    final resolvedFrom = await _resolveStationId(fromStationId, fromStation);
    final resolvedTo = await _resolveStationId(toStationId, toStation);

    final response = await apiClient.dio.get(
      ApiEndpoint.travelTripRunsByTripRunIdCarriagesByCarriageNumberSeats(
        tripRunId,
        '$carriageNumber',
      ),
      queryParameters: {
        'from': resolvedFrom ?? '',
        'to': resolvedTo ?? '',
      },
    );

    final payload = _extractPayload(response);
    if (payload is! List) return const [];
    return payload
        .whereType<Map>()
        .map((e) => SeatModel.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<BookingTermsModel> getBookingTerms() async {
    if (_cachedTerms != null) return _cachedTerms!;
    try {
      final response = await apiClient.dio.get(
        ApiEndpoint.travelRulesBookingTerms,
      );
      final payload = _extractPayload(response);
      if (payload is Map) {
        _cachedTerms = BookingTermsModel.fromJson(
          Map<String, dynamic>.from(payload),
        );
        return _cachedTerms!;
      }
    } catch (_) {
      // Fallback to default terms if offline or request fails.
    }
    return const BookingTermsModel();
  }

  String _mapPassengerType(String ticketType) {
    final t = ticketType.trim();
    if (t.contains('أجنبي') || t.toLowerCase().contains('foreign')) {
      return 'Foreigner';
    }
    return 'Egyptian';
  }

  Future<BookingConfirmationResult> bookSeat({
    required String tripRunId,
    required String seatId,
    required String fromStation,
    required String toStation,
    required PassengerModel passenger,
    required String termsVersion,
    String? fromStationId,
    String? toStationId,
  }) async {
    final resolvedFrom = await _resolveStationId(fromStationId, fromStation);
    final resolvedTo = await _resolveStationId(toStationId, toStation);

    // 1. Hold the seat first
    final holdResponse = await apiClient.dio.post(
      ApiEndpoint.postTravelTripRunsByTripRunIdSeatHolds(tripRunId),
      data: {
        'seatIds': [seatId],
        'fromStationId': resolvedFrom ?? '',
        'toStationId': resolvedTo ?? '',
      },
    );
    final holdPayload = _extractPayload(holdResponse);
    String holdId = '';
    if (holdPayload is List && holdPayload.isNotEmpty && holdPayload.first is Map) {
      final firstHold = Map<String, dynamic>.from(holdPayload.first as Map);
      holdId = (firstHold['holdId'] ?? '').toString();
    }
    if (holdId.isEmpty) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }

    // 2. Create the booking with Idempotency-Key
    final idempotencyKey =
        '${tripRunId}_${seatId}_${DateTime.now().microsecondsSinceEpoch}';
    final bookingResponse = await apiClient.dio.post(
      ApiEndpoint.postTravelBookings,
      options: Options(headers: {'Idempotency-Key': idempotencyKey}),
      data: {
        'tripRunId': tripRunId,
        'fromStationId': resolvedFrom ?? '',
        'toStationId': resolvedTo ?? '',
        'seatHoldIds': [holdId],
        'passengers': [
          {
            'fullName': passenger.fullName,
            'passengerType': _mapPassengerType(passenger.ticketType),
            'nationalId': passenger.nationalId,
            'nationality': 'Egypt',
          },
        ],
        'termsAccepted': true,
        'termsVersion': termsVersion,
      },
    );

    final bookingPayload = _extractPayload(bookingResponse);
    if (bookingPayload is! Map) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    return BookingConfirmationResult.fromJson(
      Map<String, dynamic>.from(bookingPayload),
    );
  }
}
