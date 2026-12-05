import 'package:dio/dio.dart';
import 'package:egyptianrailways/core/utils/app_strings.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
  });

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiErrorHandler {
  ApiErrorHandler._();

  static String parseError(Object error) {
    if (error is ApiException) {
      return error.message;
    }

    if (error is DioException) {
      final data = error.response?.data;
      final serverMessage = extractServerMessage(data);
      if (serverMessage != null && serverMessage.isNotEmpty) {
        return serverMessage;
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return AppStrings.connectionTimeoutError;
        case DioExceptionType.connectionError:
          return AppStrings.noConnectionError;
        default:
          return AppStrings.unexpectedError;
      }
    }

    return AppStrings.unexpectedError;
  }

  static String? extractServerMessage(dynamic data) {
    if (data is Map) {
      final errors = data['errors'] ?? data['Errors'];
      if (errors is List && errors.isNotEmpty) {
        final joined = errors
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .join('\n');
        if (joined.isNotEmpty) return joined;
      } else if (errors is Map && errors.isNotEmpty) {
        final messages = <String>[];
        for (final value in errors.values) {
          if (value is List) {
            messages.addAll(
              value.map((e) => e.toString().trim()).where((e) => e.isNotEmpty),
            );
          } else if (value != null) {
            final text = value.toString().trim();
            if (text.isNotEmpty) messages.add(text);
          }
        }
        if (messages.isNotEmpty) return messages.join('\n');
      }

      final message = (data['message'] ?? data['Message'])?.toString().trim();
      if (message != null && message.isNotEmpty) return message;

      final title = (data['title'] ?? data['Title'])?.toString().trim();
      if (title != null && title.isNotEmpty) return title;
    } else if (data is String && data.trim().isNotEmpty) {
      return data.trim();
    }

    return null;
  }
}
