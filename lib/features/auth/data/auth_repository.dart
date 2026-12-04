import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/database/secure_storage/token_storage.dart';
import 'package:egyptianrailways/core/errors/api_error_handler.dart';
import 'package:egyptianrailways/core/network/api_client.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';
import 'package:egyptianrailways/features/auth/model/auth_models.dart';

class AuthRepository {
  const AuthRepository({
    required this.apiClient,
    required this.tokenStorage,
  });

  final ApiClient apiClient;
  final TokenStorage tokenStorage;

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

  Future<AuthTokensModel> login({
    required String email,
    required String password,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthLogin,
      data: {
        'email': email,
        'password': password,
      },
    );
    final map = _ensureSuccess(response);
    final payload = map['data'];
    if (payload is! Map) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    final tokens = AuthTokensModel.fromJson(Map<String, dynamic>.from(payload));
    if (tokens.accessToken.isEmpty) {
      throw const ApiException(message: AppStrings.unexpectedError);
    }
    await tokenStorage.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
    );
    return tokens;
  }

  Future<void> register(RegisterRequestModel request) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthRegister,
      data: request.toJson(),
    );
    _ensureSuccess(response);
  }

  Future<void> confirmEmail({
    required String email,
    required String code,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthConfirmEmail,
      data: {
        'email': email,
        'code': code,
      },
    );
    _ensureSuccess(response);
  }

  Future<void> resendConfirmationCode({required String email}) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthResendConfirmationCode,
      queryParameters: {'email': email},
    );
    _ensureSuccess(response);
  }

  Future<void> forgotPassword({required String email}) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthForgotPassword,
      queryParameters: {'email': email},
    );
    _ensureSuccess(response);
  }

  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthVerifyResetCode,
      data: {
        'email': email,
        'code': code,
      },
    );
    _ensureSuccess(response);
  }

  Future<void> resendResetCode({required String email}) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthResendResetCode,
      queryParameters: {'email': email},
    );
    _ensureSuccess(response);
  }

  Future<void> resetPassword({
    required String email,
    required String otpCode,
    required String newPassword,
  }) async {
    final response = await apiClient.dio.post(
      ApiEndpoint.postAuthResetPassword,
      data: {
        'email': email,
        'otpCode': otpCode,
        'newPassword': newPassword,
      },
    );
    _ensureSuccess(response);
  }

  Future<void> logout() async {
    try {
      final response = await apiClient.dio.post(ApiEndpoint.postAuthLogout);
      _ensureSuccess(response);
    } finally {
      await tokenStorage.clearTokens();
    }
  }
}
