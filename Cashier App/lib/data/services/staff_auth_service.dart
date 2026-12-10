import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';

class StaffLoginResult {
  final String accessToken;
  final String refreshToken;
  final String role;
  final String stationId;
  final String? windowId;

  const StaffLoginResult({
    required this.accessToken,
    required this.refreshToken,
    required this.role,
    required this.stationId,
    required this.windowId,
  });

  factory StaffLoginResult.fromJson(Map<String, dynamic> json) {
    return StaffLoginResult(
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      stationId: json['stationId']?.toString() ?? '',
      windowId: json['windowId']?.toString(),
    );
  }
}

class StaffAuthService {
  final ApiClient _api;

  StaffAuthService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  Future<StaffLoginResult> login({
    required String employeeCode,
    required String password,
    String role = 'Cashier',
    String? stationId,
    String? windowId,
  }) async {
    final body = <String, dynamic>{
      'employeeCode': employeeCode,
      'password': password,
      'role': role,
    };
    if (stationId != null) body['stationId'] = stationId;
    if (windowId != null) body['windowId'] = windowId;

    final response = await _api.post('/api/staff/auth/login', body: body);
    final data = response['data'];
    if (response['isSuccess'] == false || data is! Map) {
      throw Exception(response['message'] ?? 'Staff login failed');
    }

    final result = StaffLoginResult.fromJson(
      Map<String, dynamic>.from(data),
    );
    _api.accessToken = result.accessToken;
    _api.refreshToken = result.refreshToken;
    return result;
  }

  Future<void> logout() async {
    _api.clearSession();
  }

  Future<void> requestPasswordReset(String email) async {
    final response = await _api.post(
      '/api/auth/forgot-password',
      query: {'email': email},
    );
    _ensureSuccessful(response);
  }

  Future<void> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    final response = await _api.post(
      '/api/auth/reset-password',
      body: {
        'email': email,
        'otpCode': otpCode,
        'newPassword': newPassword,
      },
    );
    _ensureSuccessful(response);
  }

  void _ensureSuccessful(Map<String, dynamic> response) {
    if (response['isSuccess'] == false) {
      throw ApiException.fromResponse(400, response);
    }
  }
}
