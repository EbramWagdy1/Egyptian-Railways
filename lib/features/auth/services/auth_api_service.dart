import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:egyptianrailways/core/network/api_constants.dart';
import 'package:http/http.dart' as http;

/// Result wrapper representing success or failure with exact messages and status codes.
class AuthApiResult<T> {
  final bool isSuccess;
  final T? data;
  final String? errorMessage;
  final int? statusCode;

  const AuthApiResult.success(this.data, {this.statusCode = 200})
      : isSuccess = true,
        errorMessage = null;

  const AuthApiResult.failure(this.errorMessage, {this.statusCode})
      : isSuccess = false,
        data = null;
}

/// Real Backend API Service for Egypt Railways Authentication
abstract class AuthApiService {
  Future<AuthApiResult<bool>> confirmEmail({
    required String email,
    required String code,
  });

  Future<AuthApiResult<bool>> resendConfirmationCode({
    required String email,
  });

  Future<AuthApiResult<bool>> forgotPassword({
    required String email,
  });

  Future<AuthApiResult<bool>> verifyResetCode({
    required String email,
    required String code,
  });

  Future<AuthApiResult<bool>> resendResetCode({
    required String email,
  });

  Future<AuthApiResult<bool>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });
}

class RealAuthApiService implements AuthApiService {
  RealAuthApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration _timeout = const Duration(seconds: 10);

  Map<String, String> get _headers => {
        'Content-Type': 'application/json; charset=UTF-8',
        'Accept': 'application/json',
      };

  String _extractErrorMessage(http.Response response, String fallback) {
    try {
      final decodedString = utf8.decode(response.bodyBytes);
      final decoded = jsonDecode(decodedString);
      if (decoded is Map<String, dynamic>) {
        if (decoded.containsKey('message') && decoded['message'] != null) {
          return decoded['message'].toString();
        }
        if (decoded.containsKey('error') && decoded['error'] != null) {
          return decoded['error'].toString();
        }
      }
    } catch (_) {}
    if (response.statusCode == 400) return 'بيانات الطلب غير صالحة';
    if (response.statusCode == 401 || response.statusCode == 403) {
      return 'غير مصرح بالعملية أو الكود غير صالح';
    }
    if (response.statusCode == 404) return 'البريد الإلكتروني أو الحساب غير موجود';
    if (response.statusCode == 422) return 'كود التحقق غير صحيح أو انتهت صلاحيته';
    if (response.statusCode >= 500) return 'خطأ في خادم السكة الحديد ($response.statusCode)';
    return fallback;
  }

  String _handleNetworkException(Object e) {
    if (e is SocketException) {
      return 'تعذر الاتصال بالخادم (${ApiConstants.baseUrl}). يرجى التحقق من تشغيل السيرفر والاتصال بالشبكة.';
    }
    if (e is TimeoutException) {
      return 'انتهت مهلة الاتصال بالخادم. يرجى المحاولة مرة أخرى.';
    }
    if (e is http.ClientException) {
      return 'خطأ في إرسال الطلب عبر الشبكة: ${e.message}';
    }
    return 'حدث خطأ غير متوقع في الاتصال: $e';
  }

  @override
  Future<AuthApiResult<bool>> confirmEmail({
    required String email,
    required String code,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.confirmEmail}');
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({'email': email, 'code': code}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const AuthApiResult.success(true);
      } else {
        return AuthApiResult.failure(
          _extractErrorMessage(response, 'فشل تأكيد الحساب'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return AuthApiResult.failure(_handleNetworkException(e));
    }
  }

  @override
  Future<AuthApiResult<bool>> resendConfirmationCode({
    required String email,
  }) async {
    final uri = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.resendConfirmationCode}');
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({'email': email}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const AuthApiResult.success(true);
      } else {
        return AuthApiResult.failure(
          _extractErrorMessage(response, 'فشل إعادة إرسال كود التأكيد'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return AuthApiResult.failure(_handleNetworkException(e));
    }
  }

  @override
  Future<AuthApiResult<bool>> forgotPassword({
    required String email,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.forgotPassword}');
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({'email': email}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const AuthApiResult.success(true);
      } else {
        return AuthApiResult.failure(
          _extractErrorMessage(response, 'فشل إرسال كود استعادة كلمة السر'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return AuthApiResult.failure(_handleNetworkException(e));
    }
  }

  @override
  Future<AuthApiResult<bool>> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final uri =
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.verifyResetCode}');
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({'email': email, 'code': code}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const AuthApiResult.success(true);
      } else {
        return AuthApiResult.failure(
          _extractErrorMessage(response, 'كود استعادة كلمة السر غير صحيح'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return AuthApiResult.failure(_handleNetworkException(e));
    }
  }

  @override
  Future<AuthApiResult<bool>> resendResetCode({
    required String email,
  }) async {
    final uri =
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resendResetCode}');
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({'email': email}),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const AuthApiResult.success(true);
      } else {
        return AuthApiResult.failure(
          _extractErrorMessage(response, 'فشل إعادة إرسال كود الاستعادة'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return AuthApiResult.failure(_handleNetworkException(e));
    }
  }

  @override
  Future<AuthApiResult<bool>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    final uri =
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.resetPassword}');
    try {
      final response = await _client
          .post(
            uri,
            headers: _headers,
            body: jsonEncode({
              'email': email,
              'code': code,
              'password': newPassword,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return const AuthApiResult.success(true);
      } else {
        return AuthApiResult.failure(
          _extractErrorMessage(response, 'فشل تعيين كلمة السر الجديدة'),
          statusCode: response.statusCode,
        );
      }
    } catch (e) {
      return AuthApiResult.failure(_handleNetworkException(e));
    }
  }
}
class MockAuthApiService implements AuthApiService {
  MockAuthApiService({
    this.shouldSucceed = true,
    this.delay = const Duration(seconds: 1),
    this.failureMessage = 'تعذر إتمام العملية في وضع التجربة',
  });

  final bool shouldSucceed;
  final Duration delay;
  final String failureMessage;

  Future<AuthApiResult<bool>> _respond() async {
    await Future.delayed(delay);
    if (shouldSucceed) {
      return const AuthApiResult.success(true);
    }
    return AuthApiResult.failure(failureMessage);
  }

  @override
  Future<AuthApiResult<bool>> confirmEmail({
    required String email,
    required String code,
  }) =>
      _respond();

  @override
  Future<AuthApiResult<bool>> resendConfirmationCode({
    required String email,
  }) =>
      _respond();

  @override
  Future<AuthApiResult<bool>> forgotPassword({
    required String email,
  }) =>
      _respond();

  @override
  Future<AuthApiResult<bool>> verifyResetCode({
    required String email,
    required String code,
  }) =>
      _respond();

  @override
  Future<AuthApiResult<bool>> resendResetCode({
    required String email,
  }) =>
      _respond();

  @override
  Future<AuthApiResult<bool>> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) =>
      _respond();
}