import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../domain/oman_place.dart';

/// Only send a short Maps code to Masar. Never forward shared text, tracking
/// parameters or an account token to a third-party URL.
class MapLink {
  static final _short = RegExp(
    r'^(?:https?://)?(maps\.app\.goo\.gl/|goo\.gl/maps/)([a-zA-Z0-9_-]{4,128})/?(?:[?#][^\s]*)?$',
    caseSensitive: false,
  );

  static String? shortUrl(String input) {
    final match = _short.firstMatch(input.trim());
    if (match == null) return null;
    return 'https://${match[1]!.toLowerCase()}${match[2]}';
  }

  static Future<String> expand(ApiClient client, String url) async {
    final response =
        await client.postJson(ApiEndpoints.mapLink, data: {'url': url});
    final target = response['url'];
    if (target is! String || target.length > 8192) {
      throw const FormatException('Invalid map response');
    }
    return target;
  }

  static List<Place> results(String input, {required bool arabic}) {
    final exact = Place.coordinates(input);
    if (exact.isNotEmpty || Place.outsideRegion(input)) return exact;
    final uri = Uri.tryParse(input);
    if (uri == null ||
        !const {'maps.google.com', 'google.com', 'www.google.com'}
            .contains(uri.host)) {
      return const [];
    }
    try {
      final params = uri.queryParameters;
      final segments = uri.pathSegments;
      final index = segments.indexWhere((s) => s == 'place' || s == 'search');
      final name = params['destination'] ??
          params['q'] ??
          params['query'] ??
          (index >= 0 && index + 1 < segments.length
              ? segments[index + 1].replaceAll('+', ' ')
              : null);
      if (name == null) return const [];
      return Place.namedArea(name, arabic: arabic);
    } on FormatException {
      return const [];
    } on ArgumentError {
      return const [];
    }
  }
}
