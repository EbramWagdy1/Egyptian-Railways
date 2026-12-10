class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? details;

  const ApiException(this.statusCode, this.message, {this.details});

  factory ApiException.fromResponse(
    int statusCode,
    Map<String, dynamic> response, {
    String? fallbackMessage,
    Map<String, dynamic>? details,
  }) {
    final title = _firstNonEmpty([
      response['message'],
      response['title'],
      response['detail'],
      response['error'],
      response['code'],
      fallbackMessage,
      'Request failed ($statusCode)',
    ]);
    final validationErrors = _formatValidationErrors(response['errors']);
    return ApiException(
      statusCode,
      validationErrors.isEmpty
          ? title
          : '$title\n${validationErrors.join('\n')}',
      details: details ?? response,
    );
  }

  @override
  String toString() => message;
}

String _firstNonEmpty(List<Object?> values) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return 'Request failed';
}

List<String> _formatValidationErrors(Object? errors) {
  if (errors is Map) {
    final formatted = <String>[];
    for (final entry in errors.entries) {
      final value = entry.value;
      if (value is Iterable) {
        for (final error in value) {
          final message = error.toString().trim();
          if (message.isNotEmpty) {
            formatted.add('${entry.key}: $message');
          }
        }
      } else {
        final message = value?.toString().trim() ?? '';
        if (message.isNotEmpty) {
          formatted.add('${entry.key}: $message');
        }
      }
    }
    return formatted;
  }
  if (errors is Iterable) {
    return errors
        .map((error) => error.toString().trim())
        .where((error) => error.isNotEmpty)
        .toList();
  }
  final error = errors?.toString().trim() ?? '';
  return error.isEmpty ? [] : [error];
}
