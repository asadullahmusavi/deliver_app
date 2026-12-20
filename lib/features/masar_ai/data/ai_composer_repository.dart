import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

class AiComposerRepository {
  AiComposerRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<String>> composeOrders(String prompt) async {
    try {
      await _apiClient.postJson(
        ApiEndpoints.aiCompose,
        data: <String, dynamic>{'prompt': prompt},
      );
    } catch (_) {
      // Demo fallback.
    }
    return const <String>[
      'Tariq Al Hinai · Sohar · Electronics accessories',
      'Nadia Al Lawati · Salalah · Document parcel',
    ];
  }
}