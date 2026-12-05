import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/constants/api_constants.dart';
import 'package:egyptianrailways/core/constants/api_endpoint.dart';
import 'package:egyptianrailways/core/database/secure_storage/token_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class ApiClient {
  final Dio dio;
  final TokenStorage tokenStorage;

  static const Set<String> _publicPaths = {
    ApiEndpoint.health,
    ApiEndpoint.postAuthLogin,
    ApiEndpoint.postAuthRegister,
    ApiEndpoint.postAuthRefresh,
    ApiEndpoint.postAuthConfirmEmail,
    ApiEndpoint.postAuthResendConfirmationCode,
    ApiEndpoint.postAuthForgotPassword,
    ApiEndpoint.postAuthVerifyResetCode,
    ApiEndpoint.postAuthResendResetCode,
    ApiEndpoint.postAuthResetPassword,
  };

  ApiClient({required this.tokenStorage})
      : dio = Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 45),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    dio.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          if (!_isPublicPath(options.path)) {
            final token = await tokenStorage.getAccessToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final statusCode = error.response?.statusCode;
          final requestOptions = error.requestOptions;
          final alreadyRetried = requestOptions.extra['retried'] == true;

          if (statusCode == 401 &&
              !alreadyRetried &&
              !_isPublicPath(requestOptions.path)) {
            final newAccessToken = await _tryRefreshToken();
            if (newAccessToken != null && newAccessToken.isNotEmpty) {
              requestOptions.headers['Authorization'] =
                  'Bearer $newAccessToken';
              requestOptions.extra['retried'] = true;
              try {
                final response = await dio.fetch(requestOptions);
                handler.resolve(response);
                return;
              } on DioException catch (retryError) {
                handler.next(retryError);
                return;
              }
            }
            await tokenStorage.clearTokens();
          }

          handler.next(error);
        },
      ),
    );

    dio.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
        enabled: kDebugMode,
        filter: (options, args) {
          // Don't print binary responses (e.g. files / images).
          return !args.isResponse || !args.hasUint8ListData;
        },
      ),
    );
  }

  bool _isPublicPath(String path) {
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    return _publicPaths.contains(normalized);
  }

  Future<String?> _tryRefreshToken() async {
    final refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final refreshDio = Dio(
        BaseOptions(
          baseUrl: ApiConstants.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: const {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
          },
        ),
      );
      final response = await refreshDio.post(
        ApiEndpoint.postAuthRefresh,
        data: {'refreshToken': refreshToken},
      );
      final body = response.data;
      if (body is Map && body['isSuccess'] == true && body['data'] is Map) {
        final data = body['data'] as Map;
        final newAccess = (data['accessToken'] ?? data['token'])?.toString();
        final newRefresh = data['refreshToken']?.toString() ?? refreshToken;
        if (newAccess != null && newAccess.isNotEmpty) {
          await tokenStorage.saveTokens(
            accessToken: newAccess,
            refreshToken: newRefresh,
          );
          return newAccess;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
