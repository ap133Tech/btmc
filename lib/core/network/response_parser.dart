// lib/core/network/response_parser.dart

import '../error/exceptions.dart';

/// Helpers to unwrap the API envelope. Per the contract there is no `success`
/// flag: success is conveyed by the HTTP status (Dio throws on non-2xx), and
/// the payload sits under a resource key such as `user`, `expense`, `leaves`.

/// Extracts a list from [data]. Checks `data` itself, then each of [keys].
/// Also unwraps a paginated container, e.g. `{ "notifications": { "data": [...] } }`.
List<dynamic> extractList(
  dynamic data, {
  List<String> keys = const ['data'],
}) {
  if (data is List) return data;
  if (data is Map<String, dynamic>) {
    for (final key in keys) {
      final payload = data[key];
      if (payload is List) return payload;
      // Paginated: payload is a map with its own `data` list.
      if (payload is Map<String, dynamic> && payload['data'] is List) {
        return payload['data'] as List;
      }
    }
  }
  throw ServerException('Unexpected list response format');
}

/// Extracts an object from [data]. Checks each of [keys], then `data` itself
/// if it already looks like the resource.
Map<String, dynamic> extractObject(
  dynamic data, {
  List<String> keys = const ['data'],
}) {
  if (data is Map<String, dynamic>) {
    for (final key in keys) {
      final payload = data[key];
      if (payload is Map<String, dynamic>) return payload;
    }
    if (data.containsKey('id')) return data;
  }
  throw ServerException('Unexpected object response format');
}
