/// Flexible recursive JSON lookup helpers for backend payloads whose exact
/// schema nesting or casing may vary slightly.
dynamic deepSearch(dynamic node, String keyLower) {
  if (node is Map) {
    for (final entry in node.entries) {
      final value = entry.value;
      if (entry.key.toString().toLowerCase() == keyLower &&
          value != null &&
          value is! Map &&
          value is! List) {
        return value;
      }
    }
    for (final entry in node.entries) {
      final found = deepSearch(entry.value, keyLower);
      if (found != null) return found;
    }
  } else if (node is List) {
    for (final item in node) {
      final found = deepSearch(item, keyLower);
      if (found != null) return found;
    }
  }
  return null;
}

/// Finds the first non-null primitive value matching any of [keys]
/// (case-insensitive) anywhere in [node].
dynamic deepFind(dynamic node, List<String> keys) {
  if (node == null) return null;
  for (final key in keys) {
    final value = deepSearch(node, key.toLowerCase());
    if (value != null) return value;
  }
  return null;
}

/// Finds the first nested [Map] or [List] matching any of [keys].
dynamic deepFindContainer(dynamic node, List<String> keys) {
  if (node is Map) {
    final lowerKeys = keys.map((k) => k.toLowerCase()).toSet();
    for (final entry in node.entries) {
      if (lowerKeys.contains(entry.key.toString().toLowerCase()) &&
          entry.value != null) {
        return entry.value;
      }
    }
    for (final entry in node.entries) {
      final found = deepFindContainer(entry.value, keys);
      if (found != null) return found;
    }
  } else if (node is List) {
    for (final item in node) {
      final found = deepFindContainer(item, keys);
      if (found != null) return found;
    }
  }
  return null;
}

int toInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse('${value ?? ''}') ?? 0;
}

double? toDoubleOrNull(dynamic value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim());
}

bool? toBoolOrNull(dynamic value) {
  if (value is bool) return value;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true') return true;
    if (lower == 'false') return false;
  }
  return null;
}

String toStr(dynamic value) => value == null ? '' : value.toString().trim();
