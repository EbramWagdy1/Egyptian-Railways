import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/cashier_models.dart';
import '../models/json_helpers.dart';

export '../models/cashier_models.dart';

class ApiService {
  ApiService._();

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://egyptrailway.runasp.net',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    ),
  );

  static void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  static void clearToken() {
    _dio.options.headers.remove('Authorization');
    staffRole = null;
    staffStation = null;
    staffWindow = null;
    staffName = null;
  }

  /// Role returned by the staff login (e.g. Conductor / Cashier).
  static String? staffRole;
  static String? staffStation;
  static String? staffWindow;
  static String? staffName;

  static bool get isCashier =>
      staffRole != null && staffRole!.toLowerCase().contains('cashier');

  static bool get isConductor =>
      staffRole != null && staffRole!.toLowerCase().contains('conductor');

  static Future<String> login({
    required String employeeCode,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/api/staff/auth/login',
        data: {'employeeCode': employeeCode, 'password': password},
      );
      debugPrint('LOGIN RESPONSE: ${response.data}');
      final body = response.data;
      if (body is Map<String, dynamic>) {
        final isSuccess = body['isSuccess'] == true;
        final payload = body['data'];
        final token = payload is Map<String, dynamic>
            ? payload['accessToken']
            : null;
        if (isSuccess && token is String && token.isNotEmpty) {
          final payloadMap = payload as Map<String, dynamic>;
          staffRole = payloadMap['role']?.toString();
          staffStation = toStr(deepFind(payloadMap, ['stationName', 'station']));
          staffWindow = toStr(deepFind(payloadMap, [
            'windowName',
            'windowNumber',
            'counterName',
            'counterNumber',
          ]));
          staffName = toStr(deepFind(payloadMap, ['fullName', 'employeeName', 'name']));
          return token;
        }
        final serverMsg = _extractServerMessage(body);
        if (serverMsg != null) {
          throw Exception(serverMsg);
        }
      }
      throw Exception('لم يتم استلام رمز الدخول من السيرفر');
    } on DioException catch (e) {
      throw Exception(_errorMessage(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Conductor
  // ---------------------------------------------------------------------------

  /// GET /api/conductor/trip-runs/current
  static Future<ConductorRun> getCurrentRun() async {
    try {
      final response = await _dio.get('/api/conductor/trip-runs/current');
      debugPrint('CURRENT RUN RESPONSE: ${response.data}');
      final data = _unwrap(response.data);
      if (data is Map<String, dynamic>) {
        return ConductorRun.fromJson(data);
      }
      throw Exception('مفيش رحلة متسجلة ليك دلوقتي');
    } on DioException catch (e) {
      throw Exception(_generalError(e));
    }
  }

  /// GET /api/conductor/trip-runs/{tripRunId}/carriages/{carriageNumber}/passengers
  static Future<List<ConductorPassenger>> getCarriagePassengers({
    required String tripRunId,
    required int carriageNumber,
    String status = 'all',
  }) async {
    try {
      final response = await _dio.get(
        '/api/conductor/trip-runs/$tripRunId/carriages/$carriageNumber/passengers',
        queryParameters: {'status': status},
      );
      debugPrint('PASSENGERS RESPONSE: ${response.data}');
      final data = _unwrap(response.data);
      dynamic list = data;
      if (data is Map<String, dynamic>) {
        list = data['items'] ?? data['passengers'] ?? data['data'];
      }
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(ConductorPassenger.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(_generalError(e));
    }
  }

  /// GET /api/conductor/trip-runs/{tripRunId}/carriages/{carriageNumber}/passengers
  static Future<CarriageCounts> getCarriageCounts({
    required String tripRunId,
    required int carriageNumber,
  }) async {
    final passengers = await getCarriagePassengers(
      tripRunId: tripRunId,
      carriageNumber: carriageNumber,
    );
    return CarriageCounts.fromPassengers(passengers);
  }

  /// GET /api/conductor/tickets/{ticketId}
  static Future<ConductorTicketDetail> getConductorTicket(
    String ticketId,
  ) async {
    try {
      final response = await _dio.get('/api/conductor/tickets/$ticketId');
      final data = _unwrap(response.data);
      if (data is Map<String, dynamic>) {
        return ConductorTicketDetail.fromJson(data);
      }
      throw Exception('تعذر تحميل بيانات التذكرة');
    } on DioException catch (e) {
      throw Exception(_generalError(e));
    }
  }

  /// POST /api/conductor/notes
  static Future<void> addConductorNote({
    required String trainRunId,
    String? ticketId,
    required String text,
  }) async {
    try {
      final response = await _dio.post(
        '/api/conductor/notes',
        data: {
          'trainRunId': trainRunId,
          if (ticketId != null && ticketId.isNotEmpty) 'ticketId': ticketId,
          'text': text,
        },
      );
      _unwrap(response.data);
    } on DioException catch (e) {
      throw Exception(_generalError(e));
    }
  }

  /// GET /api/notifications
  static Future<List<AppNotification>> getNotifications({
    String category = 'all',
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await _dio.get(
        '/api/notifications',
        queryParameters: {
          'category': category,
          'page': page,
          'pageSize': pageSize,
        },
      );
      final data = _unwrap(response.data);
      dynamic list = data;
      if (data is Map<String, dynamic>) {
        list = data['items'] ?? data['notifications'] ?? data['data'];
      }
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(AppNotification.fromJson)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      throw Exception(_generalError(e));
    }
  }

  /// POST /api/notifications/read-all
  static Future<void> markAllNotificationsRead() async {
    try {
      final response = await _dio.post('/api/notifications/read-all');
      _unwrap(response.data);
    } on DioException catch (e) {
      throw Exception(_generalError(e));
    }
  }

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  /// POST /api/conductor/scans  (QR scanned by the camera)
  static Future<ScanResult> scanQr({
    required String tripRunId,
    required String code,
  }) async {
    final trimmed = code.trim();
    try {
      return await _scanRaw({
        'code': trimmed,
        'tripRunId': tripRunId,
        'source': 'QrCamera',
      });
    } on DioException catch (e) {
      final statusCode = e.response?.statusCode;
      final errCode = (_extractErrorCode(e.response?.data) ?? '').toLowerCase();
      if (statusCode == 404 &&
          (errCode == 'invalidcode' || errCode.isEmpty) &&
          _uuidPattern.hasMatch(trimmed)) {
        return scanTicket(tripRunId: tripRunId, ticketId: trimmed);
      }
      return _handleScanDioError(e);
    }
  }

  /// POST /api/conductor/scans  (ticket picked from the manual booking lookup)
  static Future<ScanResult> scanTicket({
    required String tripRunId,
    required String ticketId,
  }) async {
    try {
      return await _scanRaw({
        'ticketId': ticketId.trim(),
        'tripRunId': tripRunId,
        'source': 'ManualEntry',
      });
    } on DioException catch (e) {
      return _handleScanDioError(e);
    }
  }

  static Future<ScanResult> _scanRaw(Map<String, dynamic> body) async {
    final response = await _dio.post('/api/conductor/scans', data: body);
    debugPrint('SCAN RESPONSE: ${response.data}');
    final data = response.data;
    if (data is Map<String, dynamic>) {
      return ScanResult.fromEnvelope(data);
    }
    return const ScanResult(isValid: true, message: 'تذكرة صالحة');
  }

  static ScanResult _handleScanDioError(DioException e) {
    // A rejected ticket (wrong train, inactive, invalid code, ...) is a
    // business result, not a technical failure: show it in the result sheet.
    final code = e.response?.statusCode;
    if (code == 400 ||
        code == 403 ||
        code == 404 ||
        code == 409 ||
        code == 422) {
      return ScanResult(
        isValid: false,
        message: localizeConductorError(e.response?.data, statusCode: code),
      );
    }
    throw Exception(_generalError(e));
  }

  /// GET /api/conductor/bookings?tripRunId=...&reference=...
  static Future<List<BookingTicket>> lookupBooking({
    required String tripRunId,
    required String reference,
  }) async {
    try {
      final response = await _dio.get(
        '/api/conductor/bookings',
        queryParameters: {'tripRunId': tripRunId, 'reference': reference},
      );
      debugPrint('BOOKING LOOKUP RESPONSE: ${response.data}');
      final data = _unwrap(response.data);
      dynamic list = data;
      if (data is Map<String, dynamic>) {
        list = data['tickets'] ?? data['items'] ?? data['data'];
      }
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map(BookingTicket.fromJson)
            .where((t) => t.ticketId.isNotEmpty)
            .toList();
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }
      throw Exception(_generalError(e));
    }
  }

  // ---------------------------------------------------------------------------
  // Cashier (M02, M07, M08, M09, M10)
  // ---------------------------------------------------------------------------

  /// GET /api/cashier/dashboard
  static Future<CashierDashboard> getCashierDashboard() async {
    try {
      final response = await _dio.get('/api/cashier/dashboard');
      final data = _unwrap(response.data);
      if (data is Map<String, dynamic>) {
        final dashboard = CashierDashboard.fromJson(data);
        if (dashboard.stationName.isNotEmpty) staffStation = dashboard.stationName;
        if (dashboard.windowLabel.isNotEmpty) staffWindow = dashboard.windowLabel;
        return dashboard;
      }
      return CashierDashboard(
        stationName: staffStation ?? '',
        windowLabel: staffWindow ?? '',
      );
    } on DioException catch (e) {
      throw Exception(_cashierError(e));
    }
  }

  /// GET /api/cashier/bookings?reference={reference}
  static Future<List<CashierTicketDetails>> cashierLookupBooking(
    String reference,
  ) async {
    try {
      final response = await _dio.get(
        '/api/cashier/bookings',
        queryParameters: {'reference': reference},
      );
      final data = _unwrap(response.data);
      final list = deepFindContainer(
        data,
        ['tickets', 'items', 'passengers', 'data'],
      );
      if (list is List) {
        return list
            .whereType<Map<String, dynamic>>()
            .map((item) => CashierTicketDetails.fromJson(
                  item,
                  bookingFallback: data,
                ))
            .where((t) => t.ticketId.isNotEmpty || t.bookingReference.isNotEmpty)
            .toList();
      }
      if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map((item) => CashierTicketDetails.fromJson(item))
            .where((t) => t.ticketId.isNotEmpty || t.bookingReference.isNotEmpty)
            .toList();
      }
      if (data is Map<String, dynamic>) {
        final single = CashierTicketDetails.fromJson(data);
        if (single.ticketId.isNotEmpty || single.bookingReference.isNotEmpty) {
          return [single];
        }
      }
      return [];
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return [];
      }
      throw Exception(_cashierError(e));
    }
  }

  /// POST /api/cashier/scans (QR scanned by camera)
  static Future<CashierScanResponse> cashierScanQr(String qrCode) {
    return _cashierScan({'qrCode': qrCode});
  }

  /// POST /api/cashier/scans (Ticket selected from manual booking lookup)
  static Future<CashierScanResponse> cashierScanTicket(
    String ticketId, {
    CashierTicketDetails? fallbackTicket,
  }) {
    return _cashierScan(
      {'ticketId': ticketId},
      fallbackTicket: fallbackTicket,
    );
  }

  static Future<CashierScanResponse> _cashierScan(
    Map<String, dynamic> body, {
    CashierTicketDetails? fallbackTicket,
  }) async {
    try {
      final response = await _dio.post('/api/cashier/scans', data: body);
      return _parseCashierScanPayload(
        statusCode: response.statusCode ?? 200,
        raw: response.data,
        fallbackTicket: fallbackTicket,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 409 || code == 422 || code == 400 || code == 404) {
        final parsed = _parseCashierScanPayload(
          statusCode: code!,
          raw: e.response?.data,
          fallbackTicket: fallbackTicket,
        );
        if (parsed.outcome != CashierScanOutcome.invalid) {
          return parsed;
        }
        return CashierScanResponse(
          outcome: CashierScanOutcome.invalid,
          ticket: parsed.ticket,
          message: _extractServerMessage(e.response?.data) ??
              (code == 404
                  ? 'التذكرة غير موجودة'
                  : 'التذكرة غير صالحة للتفعيل'),
        );
      }
      throw Exception(_cashierError(e));
    }
  }

  /// POST /api/cashier/tickets/{ticketId}/activate
  /// Used both for normal activation (`collectFine: false`, Screen 42 -> 44)
  /// and fine collection + activation (`collectFine: true`, Screen 43 -> 44).
  static Future<CashierScanResponse> activateCashierTicket({
    required String ticketId,
    bool collectFine = false,
    CashierTicketDetails? fallbackTicket,
  }) async {
    try {
      final response = await _dio.post(
        '/api/cashier/tickets/$ticketId/activate',
        data: {'collectFine': collectFine},
      );
      final raw = response.data;
      if (raw is Map<String, dynamic> && raw['isSuccess'] == false) {
        final parsed = _parseCashierScanPayload(
          statusCode: response.statusCode ?? 400,
          raw: raw,
          fallbackTicket: fallbackTicket,
        );
        if (parsed.outcome == CashierScanOutcome.alreadyActivated ||
            parsed.outcome == CashierScanOutcome.fineDue) {
          return parsed;
        }
        throw Exception(
          _extractServerMessage(raw) ?? 'تعذر تفعيل التذكرة، حاول مرة تانية',
        );
      }
      final parsedTicket = CashierTicketDetails.fromJson(raw)
          .mergeWith(fallbackTicket)
          .mergeWith(
            CashierTicketDetails(
              ticketId: ticketId,
              activatedAt: DateTime.now().toIso8601String(),
              activatedStation: staffStation ?? '',
              activatedWindow: staffWindow ?? '',
            ),
          );
      final msg = _extractServerMessage(raw) ?? 'تم تفعيل التذكرة بنجاح';
      return CashierScanResponse(
        outcome: CashierScanOutcome.readyToActivate,
        ticket: parsedTicket,
        message: msg,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 409 || code == 422) {
        final parsed = _parseCashierScanPayload(
          statusCode: code!,
          raw: e.response?.data,
          fallbackTicket: fallbackTicket,
        );
        if (parsed.outcome == CashierScanOutcome.alreadyActivated ||
            parsed.outcome == CashierScanOutcome.fineDue) {
          return parsed;
        }
      }
      throw Exception(_cashierError(e));
    }
  }

  static CashierScanResponse _parseCashierScanPayload({
    required int statusCode,
    required dynamic raw,
    CashierTicketDetails? fallbackTicket,
  }) {
    final parsedTicket = CashierTicketDetails.fromJson(raw).mergeWith(
      fallbackTicket,
    );

    final codeToken = toStr(deepFind(raw, [
      'errorCode',
      'code',
      'scanResult',
      'result',
      'status',
      'title',
    ])).toLowerCase();
    final msg = _extractServerMessage(raw) ?? parsedTicket.message;
    final msgLower = msg.toLowerCase();

    final isAlreadyFlag = toBoolOrNull(
          deepFind(raw, ['alreadyActivated', 'isAlreadyActivated']),
        ) ==
        true;
    final isFineFlag = toBoolOrNull(
          deepFind(raw, ['fineDue', 'isFineDue', 'hasFine', 'requiresFine']),
        ) ==
        true;

    if (statusCode == 409 ||
        isAlreadyFlag ||
        codeToken.contains('alreadyactivated') ||
        codeToken.contains('already_activated') ||
        msgLower.contains('already activated') ||
        msgLower.contains('مفعّلة') ||
        msgLower.contains('مفعله')) {
      final enriched = parsedTicket.mergeWith(
        CashierTicketDetails(
          ticketId: parsedTicket.ticketId,
          activatedStation: staffStation ?? '',
          activatedWindow: staffWindow ?? '',
        ),
      );
      return CashierScanResponse(
        outcome: CashierScanOutcome.alreadyActivated,
        ticket: enriched,
        message: msg.isNotEmpty ? msg : 'التذكرة مفعّلة قبل كده',
      );
    }

    if (isFineFlag ||
        parsedTicket.hasFine ||
        codeToken.contains('finedue') ||
        codeToken.contains('fine_due') ||
        (statusCode == 422 &&
            (codeToken.contains('fine') ||
                msgLower.contains('fine') ||
                msgLower.contains('غرامة')))) {
      return CashierScanResponse(
        outcome: CashierScanOutcome.fineDue,
        ticket: parsedTicket,
        message: msg.isNotEmpty ? msg : 'غرامة مستحقة على الراكب',
      );
    }

    if (statusCode >= 200 && statusCode < 300) {
      if (raw is Map<String, dynamic> && raw['isSuccess'] == false) {
        return CashierScanResponse(
          outcome: CashierScanOutcome.invalid,
          ticket: parsedTicket,
          message: msg.isNotEmpty ? msg : 'التذكرة غير صالحة للتفعيل',
        );
      }
      final statusLower = parsedTicket.status.toLowerCase();
      if (statusLower.contains('cancel') ||
          statusLower.contains('expire') ||
          statusLower.contains('invalid') ||
          statusLower.contains('refund')) {
        return CashierScanResponse(
          outcome: CashierScanOutcome.invalid,
          ticket: parsedTicket,
          message: msg.isNotEmpty ? msg : 'التذكرة غير صالحة للتفعيل',
        );
      }
      return CashierScanResponse(
        outcome: CashierScanOutcome.readyToActivate,
        ticket: parsedTicket,
        message: msg.isNotEmpty ? msg : 'التذكرة جاهزة للتفعيل',
      );
    }

    return CashierScanResponse(
      outcome: CashierScanOutcome.invalid,
      ticket: parsedTicket,
      message: msg.isNotEmpty ? msg : 'التذكرة غير صالحة للتفعيل',
    );
  }

  static String _cashierError(DioException e) {
    if (e.response?.statusCode == 404) {
      return _extractServerMessage(e.response?.data) ??
          'التذكرة أو رقم الحجز غير موجود';
    }
    if (e.response?.statusCode == 401) {
      return 'انتهت الجلسة، سجل الدخول من جديد';
    }
    if (e.response?.statusCode == 403) {
      return 'مش مسموح لك بالوصول لبيانات الشباك';
    }
    final message = _errorMessage(e);
    final code = e.response?.statusCode;
    return code == null ? message : '$message (كود $code)';
  }

  /// Returns `data` of the standard `{isSuccess, message, data, errors}`
  /// envelope (supporting both camelCase and PascalCase), or throws the server
  /// message when `isSuccess` is false.
  static dynamic _unwrap(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body['isSuccess'] == false || body['IsSuccess'] == false) {
        throw Exception(
          _extractServerMessage(body) ?? 'حدث خطأ، حاول مرة تانية',
        );
      }
      return body['data'] ?? body['Data'];
    }
    return body;
  }

  static String? _extractErrorCode(dynamic responseData) {
    if (responseData is Map) {
      final dataNode = responseData['data'] ?? responseData['Data'];
      if (dataNode is Map) {
        final code = toStr(deepFind(dataNode, ['code']));
        if (code.isNotEmpty) return code;
      }
      final topCode = toStr(deepFind(responseData, ['errorCode', 'code']));
      if (topCode.isNotEmpty) return topCode;
    }
    return null;
  }

  /// Maps Conductor backend error codes / messages to user-friendly Arabic text.
  static String localizeConductorError(
    dynamic responseData, {
    int? statusCode,
  }) {
    final code = (_extractErrorCode(responseData) ?? '').toLowerCase();
    switch (code) {
      case 'triprunnotassigned':
        return 'الرحلة دي مش مسندة ليك ككمسري';
      case 'noactivetrip':
        return 'مفيش رحلة مسندة ليك النهاردة حالياً';
      case 'invalidscansource':
        return 'مصدر الفحص غير صحيح';
      case 'invalidcode':
        return 'الكود ده مش مطابق لأي تذكرة';
      case 'bookingnotfound':
        return 'مفيش تذاكر بالرقم ده في العربات المسندة ليك';
      case 'ticketnotactivated':
      case 'ticketinactive':
        return 'التذكرة غير مفعّلة من شباك التذاكر';
      case 'wrongtrain':
      case 'wrongtriprun':
        return 'التذكرة دي لقطار أو رحلة تانية';
      case 'wrongcarriage':
        return 'التذكرة دي لعربة تانية';
    }

    final serverMsg = _extractServerMessage(responseData);
    if (serverMsg != null && serverMsg.trim().isNotEmpty) {
      return serverMsg;
    }

    switch (statusCode) {
      case 400:
        return 'البيانات المرسلة غير صحيحة';
      case 401:
        return 'انتهت الجلسة، سجل الدخول من جديد';
      case 403:
        return 'مش مسموح لك بالوصول للبيانات دي';
      case 404:
        return 'البيانات غير موجودة';
      case 409:
        return 'تعارض في حالة التذكرة';
      case 422:
        return 'لا يمكن تنفيذ العملية على التذكرة دي';
      default:
        return 'حدث خطأ، حاول مرة تانية';
    }
  }

  /// Error text for authenticated (non-login) calls.
  static String _generalError(DioException e) {
    debugPrint('API ERROR ${e.requestOptions.method} ${e.requestOptions.path} '
        '-> ${e.response?.statusCode}: ${e.response?.data}');
    final statusCode = e.response?.statusCode;
    if (statusCode == 401) {
      return 'انتهت الجلسة، سجل الدخول من جديد';
    }
    if (statusCode == 404) {
      final hasSpecificInfo = _extractErrorCode(e.response?.data) != null ||
          _extractServerMessage(e.response?.data) != null;
      if (!hasSpecificInfo) {
        return 'مفيش بيانات متسجلة ليك دلوقتي (رحلة أو عربة مسندة)';
      }
      return localizeConductorError(e.response?.data, statusCode: statusCode);
    }
    if (statusCode == 400 ||
        statusCode == 403 ||
        statusCode == 409 ||
        statusCode == 422) {
      return localizeConductorError(e.response?.data, statusCode: statusCode);
    }
    final message = _errorMessage(e);
    return statusCode == null ? message : '$message (كود $statusCode)';
  }

  static String? _extractServerMessage(dynamic responseData) {
    if (responseData is Map) {
      final errors = responseData['errors'] ?? responseData['Errors'];
      if (errors is List && errors.isNotEmpty) {
        final firstError = errors.firstWhere(
          (item) => item != null && item.toString().trim().isNotEmpty,
          orElse: () => null,
        );
        if (firstError != null) return firstError.toString();
      }
      for (final key in ['message', 'Message', 'detail', 'Detail', 'title', 'Title']) {
        final val = responseData[key];
        if (val is String && val.trim().isNotEmpty) {
          return val;
        }
      }
    }
    return null;
  }

  static String _errorMessage(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return 'مشكلة في الاتصال، تأكد من الإنترنت';
      default:
        final serverMsg = _extractServerMessage(e.response?.data);
        if (serverMsg != null) {
          return serverMsg;
        }
        switch (e.response?.statusCode) {
          case 400:
            return 'بيانات الدخول غير صحيحة';
          case 401:
            return 'كود الموظف أو الرقم السري خاطئ';
          case 403:
            return 'غير مصرح لك بالدخول';
          default:
            return 'حدث خطأ، حاولي مرة تانية';
        }
    }
  }
}


// =============================================================================
// Conductor models
//
// The swagger only lists the conductor endpoints (not their schemas), so the
// parsers below search the JSON (including nested objects) for a list of
// likely key names. If the backend uses a different name, add it to the
// matching list of aliases: that is the only place that needs to change.
// =============================================================================

dynamic _search(dynamic node, String key) {
  if (node is Map) {
    for (final e in node.entries) {
      final v = e.value;
      if (e.key.toString().toLowerCase() == key && v != null && v is! Map && v is! List) {
        return v;
      }
    }
    for (final e in node.entries) {
      final r = _search(e.value, key);
      if (r != null) return r;
    }
  } else if (node is List) {
    for (final item in node) {
      final r = _search(item, key);
      if (r != null) return r;
    }
  }
  return null;
}

dynamic _deepFind(dynamic node, List<String> keys) {
  for (final key in keys) {
    final v = _search(node, key.toLowerCase());
    if (v != null) return v;
  }
  return null;
}

int _toInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse('${v ?? ''}') ?? 0;
}

String _toStr(dynamic v) => v == null ? '' : v.toString();

class CarriageCounts {
  final int total;
  final int valid;
  final int invalid;

  const CarriageCounts({this.total = 0, this.valid = 0, this.invalid = 0});

  /// Passengers not scanned yet.
  int get unchecked {
    final left = total - valid - invalid;
    return left < 0 ? 0 : left;
  }

  /// Passengers already scanned successfully.
  int get checked => valid;

  double get progress => total == 0 ? 0 : (checked / total).clamp(0.0, 1.0);

  int get percent => (progress * 100).round();

  factory CarriageCounts.fromPassengers(List<dynamic> passengers) {
    var valid = 0;
    var invalid = 0;
    for (final p in passengers) {
      final status = (p is ConductorPassenger
              ? p.status
              : _toStr(_deepFind(
                  p,
                  ['status', 'scanStatus', 'checkStatus', 'validationStatus'],
                )))
          .toLowerCase();
      const unchecked = [
        'unchecked',
        'notchecked',
        'not_checked',
        'pending',
        'unscanned',
      ];
      const bad = [
        'invalid',
        'reject',
        'fine',
        'unpaid',
        'cancel',
        'expire',
        'inactive',
        'notactivated',
        'not_activated',
        'unactivated',
      ];
      const good = ['valid', 'checked', 'board', 'verified', 'scanned'];
      if (unchecked.any(status.contains)) continue;
      if (bad.any(status.contains)) {
        invalid++;
      } else if (good.any(status.contains)) {
        valid++;
      }
    }
    return CarriageCounts(
      total: passengers.length,
      valid: valid,
      invalid: invalid,
    );
  }
}

class ConductorRun {
  final String tripRunId;
  final String trainNumber;
  final String origin;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final String className;
  final String travelDate;
  final int carriageNumber;
  final List<int> carriages;
  final CarriageCounts counts;

  const ConductorRun({
    required this.tripRunId,
    required this.trainNumber,
    required this.origin,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.className,
    required this.travelDate,
    required this.carriageNumber,
    required this.carriages,
    required this.counts,
  });

  factory ConductorRun.fromJson(Map<String, dynamic> json) {
    var carriageNumber = _toInt(
      _deepFind(json, ['carriageNumber', 'carriageNo', 'carriage']),
    );

    final carriages = <int>{};
    final rawList = json['carriages'] ??
        json['carriageNumbers'] ??
        json['assignedCarriages'];
    if (rawList is List) {
      for (final c in rawList) {
        final n = c is Map
            ? _toInt(_deepFind(c, ['carriageNumber', 'number']))
            : _toInt(c);
        if (n > 0) carriages.add(n);
      }
    }
    if (carriageNumber > 0) carriages.add(carriageNumber);
    final sortedCarriages = carriages.toList()..sort();
    if (carriageNumber == 0 && sortedCarriages.isNotEmpty) {
      carriageNumber = sortedCarriages.first;
    }

    final total = _toInt(_deepFind(json, [
      'totalPassengers',
      'totalTickets',
      'passengerCount',
      'passengersCount',
      'totalCount',
      'total',
    ]));
    final valid = _toInt(_deepFind(json, [
      'validCount',
      'validatedCount',
      'checkedCount',
      'checkedInCount',
      'validPassengers',
      'boardedCount',
      'checked',
    ]));
    final invalid = _toInt(_deepFind(json, [
      'invalidCount',
      'rejectedCount',
      'invalidPassengers',
      'unpaidCount',
      'notClosedCount',
      'inactiveCount',
      'inactive',
    ]));

    var origin = _toStr(_deepFind(json, [
      'originStationName',
      'originStation',
      'origin',
      'fromStationName',
      'fromStation',
      'departureStation',
    ]));
    var destination = _toStr(_deepFind(json, [
      'destinationStationName',
      'destinationStation',
      'destination',
      'toStationName',
      'toStation',
      'arrivalStation',
    ]));

    if (origin.isEmpty || destination.isEmpty) {
      final route = _toStr(_deepFind(json, ['route', 'routeName']));
      if (route.isNotEmpty) {
        final parts = route.split(RegExp(r'\s*(?:-|–|—|->|←|→)\s*'));
        if (parts.length >= 2) {
          if (origin.isEmpty) origin = parts.first.trim();
          if (destination.isEmpty) destination = parts.last.trim();
        } else if (origin.isEmpty) {
          origin = route;
        }
      }
    }

    final departureTime = _toStr(_deepFind(json, [
      'departureTime',
      'departureAt',
      'departsAt',
      'departure',
    ]));
    final arrivalTime = _toStr(_deepFind(json, [
      'arrivalTime',
      'arrivalAt',
      'arrivesAt',
      'arrival',
    ]));
    var travelDate = _toStr(_deepFind(json, [
      'travelDate',
      'departureDate',
      'date',
    ]));
    if (travelDate.isEmpty && departureTime.isNotEmpty) {
      travelDate = departureTime;
    }

    return ConductorRun(
      tripRunId: _toStr(_deepFind(json, ['tripRunId', 'runId'])),
      trainNumber: _toStr(_deepFind(json, ['trainNumber', 'trainNo'])),
      origin: origin,
      destination: destination,
      departureTime: departureTime,
      arrivalTime: arrivalTime,
      className: _toStr(_deepFind(json, [
        'className',
        'ticketClass',
        'classType',
        'trainClass',
        'serviceClass',
        'class',
      ])),
      travelDate: travelDate,
      carriageNumber: carriageNumber,
      carriages: sortedCarriages,
      counts: CarriageCounts(total: total, valid: valid, invalid: invalid),
    );
  }
}

class ScanResult {
  final bool isValid;
  final String message;
  final String? passengerName;
  final String? seat;
  final bool alreadyChecked;
  final double? fineAmount;
  final List<String> warnings;
  final String? carriageNumber;
  final String? ticketId;
  final String? bookingReference;

  const ScanResult({
    required this.isValid,
    required this.message,
    this.passengerName,
    this.seat,
    this.alreadyChecked = false,
    this.fineAmount,
    this.warnings = const [],
    this.carriageNumber,
    this.ticketId,
    this.bookingReference,
  });

  factory ScanResult.fromEnvelope(Map<String, dynamic> body) {
    final data = body['data'] ?? body['Data'];

    var isValid = body['isSuccess'] == true || body['IsSuccess'] == true;
    final alreadyChecked =
        toBoolOrNull(_deepFind(data, ['alreadyChecked', 'isAlreadyChecked'])) ??
            false;
    final fineAmount = toDoubleOrNull(
      _deepFind(data, ['fineAmount', 'outstandingFineAmount', 'penaltyAmount']),
    );

    final warnings = <String>[];
    if (data is Map) {
      final rawWarnings = data['warnings'];
      if (rawWarnings is List) {
        for (final w in rawWarnings) {
          final s = _toStr(w).trim();
          if (s.isNotEmpty) warnings.add(s);
        }
      }
    }

    final resultToken = _toStr(
      _deepFind(data, ['result', 'scanResult', 'status']),
    ).toLowerCase();
    final flag =
        _deepFind(data, ['isValid', 'valid', 'isValidated', 'validated']);
    if (flag is bool) {
      isValid = isValid && flag;
    } else if (resultToken.isNotEmpty) {
      const badTokens = [
        'invalid',
        'reject',
        'fine',
        'cancel',
        'expire',
        'inactive',
        'notactivated',
        'unactivated',
        'wrong',
        'unpaid',
        'denied',
        'fail',
      ];
      if (badTokens.any(resultToken.contains)) {
        isValid = false;
      }
    }

    var message =
        _toStr(_deepFind(data, ['message', 'reason', 'statusMessage'])).trim();
    if (message.isEmpty && warnings.isNotEmpty) {
      message = warnings.join(' • ');
    }
    if (message.isEmpty) {
      if (!isValid) {
        if (resultToken.contains('inactive') ||
            resultToken.contains('notactivated') ||
            resultToken.contains('unactivated')) {
          message = 'التذكرة غير مفعّلة من شباك التذاكر';
        } else if (resultToken.contains('fine')) {
          message = 'على التذكرة غرامة مستحقة';
        } else if (resultToken.contains('cancel')) {
          message = 'التذكرة ملغاة';
        } else {
          final serverMsg = _toStr(body['message'] ?? body['Message']).trim();
          message =
              serverMsg.isNotEmpty ? serverMsg : 'التذكرة غير صالحة';
        }
      } else if (alreadyChecked) {
        message = 'تم فحص التذكرة دي مسبقاً';
      } else {
        message = 'تذكرة صالحة';
      }
    }

    final ticketNode = data is Map ? (data['ticket'] ?? data) : data;
    final name = _toStr(_deepFind(ticketNode, ['passengerName', 'fullName', 'name']));
    final seat = _toStr(_deepFind(ticketNode, ['seatNumber', 'seatLabel', 'seat']));
    final carriage = _toStr(_deepFind(ticketNode, ['carriageNumber', 'carriageNo']));
    final ticketId = _toStr(_deepFind(ticketNode, ['ticketId', 'id']));
    final bookingRef = _toStr(_deepFind(ticketNode, ['bookingReference', 'reference']));

    return ScanResult(
      isValid: isValid,
      message: message,
      passengerName: name.isEmpty ? null : name,
      seat: seat.isEmpty ? null : seat,
      alreadyChecked: alreadyChecked,
      fineAmount: fineAmount,
      warnings: warnings,
      carriageNumber: carriage.isEmpty ? null : carriage,
      ticketId: ticketId.isEmpty ? null : ticketId,
      bookingReference: bookingRef.isEmpty ? null : bookingRef,
    );
  }
}

class BookingTicket {
  final String ticketId;
  final String passengerName;
  final String seat;
  final String bookingReference;
  final int carriageNumber;
  final String status;

  const BookingTicket({
    required this.ticketId,
    required this.passengerName,
    required this.seat,
    this.bookingReference = '',
    this.carriageNumber = 0,
    this.status = '',
  });

  factory BookingTicket.fromJson(Map<String, dynamic> json) {
    return BookingTicket(
      ticketId: _toStr(_deepFind(json, ['ticketId', 'id'])),
      passengerName: _toStr(_deepFind(json, ['passengerName', 'fullName', 'name'])),
      seat: _toStr(_deepFind(json, ['seatNumber', 'seatLabel', 'seat'])),
      bookingReference:
          _toStr(_deepFind(json, ['bookingReference', 'reference'])),
      carriageNumber: _toInt(_deepFind(json, ['carriageNumber', 'carriageNo'])),
      status: _toStr(_deepFind(json, ['status'])),
    );
  }
}

class ConductorPassenger {
  final String ticketId;
  final String bookingReference;
  final int seatNumber;
  final String passengerName;
  final String status;
  final String checkedAt;

  const ConductorPassenger({
    required this.ticketId,
    required this.bookingReference,
    required this.seatNumber,
    required this.passengerName,
    required this.status,
    this.checkedAt = '',
  });

  bool get isChecked {
    final s = status.toLowerCase();
    return s.contains('checked') && !s.contains('not') && !s.contains('un');
  }

  bool get isInactive {
    final s = status.toLowerCase();
    return s.contains('inactive') ||
        s.contains('unactivated') ||
        s.contains('notactivated') ||
        s.contains('cancel') ||
        s.contains('invalid');
  }

  factory ConductorPassenger.fromJson(Map<String, dynamic> json) {
    return ConductorPassenger(
      ticketId: _toStr(_deepFind(json, ['ticketId', 'id'])),
      bookingReference:
          _toStr(_deepFind(json, ['bookingReference', 'reference'])),
      seatNumber: _toInt(_deepFind(json, ['seatNumber', 'seat'])),
      passengerName:
          _toStr(_deepFind(json, ['passengerName', 'fullName', 'name'])),
      status: _toStr(_deepFind(json, ['status', 'scanStatus', 'checkStatus'])),
      checkedAt: _toStr(_deepFind(json, ['checkedAt'])),
    );
  }
}

class ConductorTicketDetail {
  final String ticketId;
  final String bookingReference;
  final String status;
  final String passengerName;
  final String trainNumber;
  final String travelDate;
  final String fromStation;
  final String toStation;
  final String departure;
  final int carriageNumber;
  final int seatNumber;
  final bool isChecked;
  final String checkedAt;
  final double outstandingFineAmount;

  const ConductorTicketDetail({
    required this.ticketId,
    required this.bookingReference,
    required this.status,
    required this.passengerName,
    required this.trainNumber,
    required this.travelDate,
    required this.fromStation,
    required this.toStation,
    required this.departure,
    required this.carriageNumber,
    required this.seatNumber,
    required this.isChecked,
    this.checkedAt = '',
    this.outstandingFineAmount = 0,
  });

  factory ConductorTicketDetail.fromJson(Map<String, dynamic> json) {
    final ticketNode = json['ticket'] is Map<String, dynamic>
        ? json['ticket'] as Map<String, dynamic>
        : json;
    return ConductorTicketDetail(
      ticketId: _toStr(_deepFind(ticketNode, ['ticketId', 'id'])),
      bookingReference:
          _toStr(_deepFind(ticketNode, ['bookingReference', 'reference'])),
      status: _toStr(_deepFind(ticketNode, ['status'])),
      passengerName:
          _toStr(_deepFind(ticketNode, ['passengerName', 'fullName', 'name'])),
      trainNumber: _toStr(_deepFind(ticketNode, ['trainNumber', 'trainNo'])),
      travelDate: _toStr(_deepFind(ticketNode, ['travelDate', 'date'])),
      fromStation: _toStr(_deepFind(ticketNode, ['fromStation', 'origin'])),
      toStation: _toStr(_deepFind(ticketNode, ['toStation', 'destination'])),
      departure: _toStr(_deepFind(ticketNode, ['departure', 'departureTime'])),
      carriageNumber:
          _toInt(_deepFind(ticketNode, ['carriageNumber', 'carriageNo'])),
      seatNumber: _toInt(_deepFind(ticketNode, ['seatNumber', 'seat'])),
      isChecked: toBoolOrNull(_deepFind(json, ['isChecked', 'checked'])) ?? false,
      checkedAt: _toStr(_deepFind(json, ['checkedAt'])),
      outstandingFineAmount: toDoubleOrNull(
            _deepFind(json, ['outstandingFineAmount', 'fineAmount']),
          ) ??
          0,
    );
  }
}

class AppNotification {
  final String id;
  final String type;
  final String title;
  final String body;
  final String ticketId;
  final String tripRunId;
  final bool isRead;
  final String createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.ticketId = '',
    this.tripRunId = '',
    this.isRead = false,
    this.createdAt = '',
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: _toStr(_deepFind(json, ['id'])),
      type: _toStr(_deepFind(json, ['type'])),
      title: _toStr(_deepFind(json, ['title'])),
      body: _toStr(_deepFind(json, ['body', 'message'])),
      ticketId: _toStr(_deepFind(json, ['ticketId'])),
      tripRunId: _toStr(_deepFind(json, ['tripRunId'])),
      isRead: toBoolOrNull(_deepFind(json, ['isRead'])) ?? false,
      createdAt: _toStr(_deepFind(json, ['createdAt'])),
    );
  }
}
