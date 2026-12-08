// ignore_for_file: always_specify_types

extension MapExtension on Map<String, dynamic> {
  /// [clean]
  /// * returns a new map; the original map (and its nested maps and lists)
  ///   are left untouched
  /// * trims strings
  /// * calls clean() on submaps and on maps inside lists
  /// * preserves null fields, empty strings, empty lists and empty maps:
  ///   no data is dropped, so empty data stays present in API responses
  Map<String, dynamic> clean() {
    final Map<String, dynamic> result = <String, dynamic>{};
    for (final MapEntry<String, dynamic> entry in entries) {
      result[entry.key] = _cleanValue(entry.value);
    }
    return result;
  }
}

dynamic _cleanValue(dynamic value) {
  if (value is String) return value.trim();
  if (value is Map<String, dynamic>) return value.clean();
  if (value is Map) {
    final Map<dynamic, dynamic> result = <dynamic, dynamic>{};
    for (final MapEntry<dynamic, dynamic> entry in value.entries) {
      result[entry.key] = _cleanValue(entry.value);
    }
    return result;
  }
  if (value is List) return value.map(_cleanValue).toList();
  return value;
}
