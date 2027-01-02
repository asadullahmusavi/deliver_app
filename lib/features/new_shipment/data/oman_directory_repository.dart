import 'package:flutter/foundation.dart';

import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/oman_place.dart';

/// Load the public place names once per signed-in client. No search text,
/// customer address or device position is sent to this endpoint.
class OmanDirectoryRepository {
  static final _cache =
      Expando<({DateTime expires, Future<OmanDirectory?> data})>();

  static Future<OmanDirectory?> load(ApiClient client) {
    final current = _cache[client];
    if (current != null && DateTime.now().isBefore(current.expires)) {
      return current.data;
    }
    final data = _fetch(client);
    _cache[client] = (
      expires: DateTime.now().add(const Duration(minutes: 30)),
      data: data,
    );
    data.then((directory) {
      if (directory == null && _cache[client]?.data == data) {
        _cache[client] = null;
      }
    });
    return data;
  }

  static Future<OmanDirectory?> _fetch(ApiClient client) async {
    try {
      final response = await client
          .getJson(ApiEndpoints.locations, queryParameters: {'areas': 1});
      // The nationwide catalog can exceed a megabyte. Build the search
      // index off the UI thread where the platform supports isolates.
      return await compute(OmanDirectory.parse, response);
    } on AppException {
      return null;
    } on FormatException {
      return null;
    }
  }
}
