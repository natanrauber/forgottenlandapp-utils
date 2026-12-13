import 'dart:convert';

import 'package:shelf/shelf.dart';

import '../utils.dart';

Map<String, Object> _responseHeader({Map<String, Object>? add}) {
  final Map<String, Object> defaultHeader = <String, Object>{
    "Content-Type": "application/json",
  };
  Map<String, Object> map = <String, Object>{};
  map.addEntries(defaultHeader.entries);
  if (add != null) map.addEntries(add.entries);
  return map;
}

String _responseBody({Map<String, dynamic>? add}) {
  final Map<String, dynamic> defaultBody = <String, dynamic>{
    "server_time": DT.germany.timeStamp(),
    "tibia_time": DT.tibia.timeStamp(),
  };
  Map<String, dynamic> map = <String, dynamic>{};
  map.addEntries(defaultBody.entries);
  if (add != null) {
    // Sanitize first: values are converted to something jsonEncode can
    // always encode, so building the body can never throw — and clean()
    // below never sees a cyclic or otherwise unencodable value either.
    for (final MapEntry<String, dynamic> entry in add.entries) {
      map[entry.key] = _jsonSafe(entry.value);
    }
  }
  return jsonEncode(map.clean());
}

/// Converts [value] into something [jsonEncode] can always encode:
/// JSON-native values pass through (non-finite doubles — NaN and the
/// infinities, which [jsonEncode] rejects — become their `toString()`,
/// like the other unencodable values below); maps and iterables are converted
/// recursively (non-String map keys via `toString()`); objects that
/// define `toJson()` keep their structured form; cyclic references are
/// cut off; anything else is replaced by its `toString()`.
dynamic _jsonSafe(dynamic value, [Set<Object>? seen]) {
  if (value == null || value is String || value is bool) return value;
  if (value is num) return value.isFinite ? value : value.toString();
  seen ??= Set<Object>.identity();
  if (value is Map<dynamic, dynamic>) {
    if (!seen.add(value)) return '[Circular reference]';
    try {
      final Map<String, dynamic> result = <String, dynamic>{};
      for (final MapEntry<dynamic, dynamic> entry in value.entries) {
        result[entry.key.toString()] = _jsonSafe(entry.value, seen);
      }
      return result;
    } finally {
      seen.remove(value);
    }
  }
  if (value is Iterable<dynamic>) {
    if (!seen.add(value)) return '[Circular reference]';
    try {
      return <dynamic>[for (final dynamic element in value) _jsonSafe(element, seen)];
    } finally {
      seen.remove(value);
    }
  }
  if (!seen.add(value)) return '[Circular reference]';
  try {
    bool hasJson = false;
    dynamic json;
    try {
      json = (value as dynamic).toJson();
      hasJson = true;
    } catch (_) {
      hasJson = false;
    }
    if (hasJson) return _jsonSafe(json, seen);
    try {
      return value.toString();
    } catch (_) {
      return '[Unencodable value]';
    }
  } finally {
    seen.remove(value);
  }
}

class ApiResponse extends Response {
  ApiResponse.success({dynamic data})
      : super(
          200,
          headers: _responseHeader(),
          body: _responseBody(
            add: <String, dynamic>{
              "response": 'Success',
              "data": data,
            },
          ),
        );

  ApiResponse.accepted()
      : super(
          202,
          headers: _responseHeader(),
          body: _responseBody(add: <String, dynamic>{"response": 'Accepted'}),
        );

  // Temporarily changed status code from 204 to 200 due to a bug:
  // upstream connect error or disconnect/reset before headers. reset reason: protocol error
  ApiResponse.noContent()
      : super(
          200,
          headers: _responseHeader(),
          body: _responseBody(add: <String, dynamic>{"response": 'No Content'}),
        );

  ApiResponse.notFound()
      : super(
          404,
          headers: _responseHeader(),
          body: _responseBody(add: <String, dynamic>{"response": 'Not Found'}),
        );

  ApiResponse.notAcceptable()
      : super(
          406,
          headers: _responseHeader(),
          body: _responseBody(add: <String, dynamic>{"response": 'Not Acceptable'}),
        );

  ApiResponse.conflict()
      : super(
          409,
          headers: _responseHeader(),
          body: _responseBody(add: <String, dynamic>{"response": 'Conflict'}),
        );

  ApiResponse.error(dynamic e)
      : super(
          500,
          headers: _responseHeader(),
          body: _errorBody(e),
        );

  /// Logs the full exception server-side and returns a generic error
  /// body, so no internal details (paths, credentials, stack traces)
  /// leak to clients.
  static String _errorBody(dynamic e) {
    customPrint('ApiResponse.error: $e', color: PrintColor.red);
    if (e is Error) customPrint(e.stackTrace, color: PrintColor.red);
    return _responseBody(add: <String, dynamic>{'response': 'Internal Server Error'});
  }
}
