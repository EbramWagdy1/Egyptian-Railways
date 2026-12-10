import '../../core/network/api_client.dart';

class CashierApiService {
  final ApiClient _api;

  CashierApiService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  Future<Map<String, dynamic>> dashboard() async =>
      _unwrap(await _api.get('/api/cashier/dashboard'));

  Future<List<dynamic>> trips({
    required String fromStationId,
    required String toStationId,
    required String date,
    int passengerCount = 1,
    String? travelClass,
  }) async {
    final query = <String, String>{
      'fromStationId': fromStationId,
      'toStationId': toStationId,
      'date': date,
      'passengerCount': '$passengerCount',
      if (travelClass != null) 'class': travelClass,
    };
    final response = await _api.get('/api/travel/trips/search', query: query);
    return _unwrapList(response);
  }

  Future<List<dynamic>> stations() async {
    final response = await _api.get('/api/travel/stations');
    return _unwrapList(response);
  }

  Future<Map<String, dynamic>> bookingTerms() async {
    final response = await _api.get('/api/travel/rules/booking-terms');
    return _unwrap(response);
  }

  Future<List<dynamic>> stationWindows(String stationId) async {
    final response = await _api.get('/api/travel/stations/$stationId/windows');
    return _unwrapList(response);
  }

  Future<List<dynamic>> carriages(
    String tripRunId, {
    required String fromStationId,
    required String toStationId,
  }) async {
    final response = await _api.get(
      '/api/travel/trip-runs/$tripRunId/carriages',
      query: {'from': fromStationId, 'to': toStationId},
    );
    return _unwrapList(response);
  }

  Future<List<dynamic>> seats(
    String tripRunId,
    int carriageNumber, {
    required String fromStationId,
    required String toStationId,
  }) async {
    final response = await _api.get(
      '/api/travel/trip-runs/$tripRunId/carriages/$carriageNumber/seats',
      query: {'from': fromStationId, 'to': toStationId},
    );
    return _unwrapList(response);
  }

  Future<List<dynamic>> holdSeats({
    required String tripRunId,
    required List<String> seatIds,
    required String fromStationId,
    required String toStationId,
  }) async {
    final response = await _api.post(
      '/api/travel/trip-runs/$tripRunId/seat-holds',
      body: {
        'seatIds': seatIds,
        'fromStationId': fromStationId,
        'toStationId': toStationId,
      },
    );
    return _unwrapList(response);
  }

  Future<Map<String, dynamic>> createWalkInBooking({
    required String tripRunId,
    required String fromStationId,
    required String toStationId,
    required List<String> seatHoldIds,
    required List<Map<String, dynamic>> passengers,
    required String termsVersion,
    bool termsAccepted = true,
  }) async {
    final body = <String, dynamic>{
      'tripRunId': tripRunId,
      'fromStationId': fromStationId,
      'toStationId': toStationId,
      'seatHoldIds': seatHoldIds,
      'passengers': passengers,
      'termsAccepted': termsAccepted,
      'termsVersion': termsVersion,
    };
    final response =
        await _api.post('/api/travel/cashier/walk-in-bookings', body: body);
    return _unwrap(response);
  }

  Future<Map<String, dynamic>> scanTicket({
    required String code,
    String source = 'QrCamera',
  }) async {
    final response = await _api.post(
      '/api/cashier/scans',
      body: {'code': code, 'source': source},
    );
    return _unwrap(response);
  }

  Future<Map<String, dynamic>> ticket(String ticketId) async =>
      _unwrap(await _api.get('/api/cashier/tickets/$ticketId'));

  Future<List<dynamic>> findBooking(String reference) async {
    final response = await _api.get(
      '/api/cashier/bookings',
      query: {'reference': reference},
    );
    return _unwrapList(response);
  }

  Future<Map<String, dynamic>> activateTicket({
    required String ticketId,
    required bool idVerified,
    required bool nameMatches,
    bool collectFine = false,
    String source = 'ManualEntry',
  }) async {
    final response = await _api.post(
      '/api/cashier/tickets/$ticketId/activate',
      body: {
        'idVerified': idVerified,
        'nameMatches': nameMatches,
        'source': source,
        'collectFine': collectFine,
      },
    );
    return _unwrap(response);
  }

  Future<Map<String, dynamic>> cancelBooking({
    required String reference,
    String? reason,
    String? comment,
    required String idempotencyKey,
  }) async {
    final response = await _api.post(
      '/api/cashier/bookings/$reference/cancel',
      body: {
        if (reason != null) 'reason': reason,
        if (comment != null) 'comment': comment,
      },
      headers: {'Idempotency-Key': idempotencyKey},
    );
    return _unwrap(response);
  }

  Future<List<dynamic>> transactions({
    String status = 'All',
    String? search,
  }) async {
    final response = await _api.get(
      '/api/cashier/transactions',
      query: {
        'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );
    return _unwrapList(response);
  }

  Future<Map<String, dynamic>> currentShift() async =>
      _unwrap(await _api.get('/api/cashier/shifts/current'));

  Future<Map<String, dynamic>> closeShift({
    required String shiftId,
    required double countedCash,
    String? differenceNote,
  }) async {
    final response = await _api.post(
      '/api/cashier/shifts/$shiftId/close',
      body: {
        'countedCash': countedCash,
        if (differenceNote != null) 'differenceNote': differenceNote,
      },
    );
    return _unwrap(response);
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['isSuccess'] == false) {
      throw Exception(response['message'] ?? 'API request failed');
    }
    return data is Map ? Map<String, dynamic>.from(data) : response;
  }

  List<dynamic> _unwrapList(Map<String, dynamic> response) {
    final data = response['data'];
    if (response['isSuccess'] == false) {
      throw Exception(response['message'] ?? 'API request failed');
    }
    return data is List ? data : const <dynamic>[];
  }
}
