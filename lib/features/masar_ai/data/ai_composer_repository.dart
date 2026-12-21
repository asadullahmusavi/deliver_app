import '../../../core/config/env.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';

class AiComposerRepository {
  AiComposerRepository(this._client);
  final ApiClient _client;

  Future<List<String>> composeOrders(String prompt) async {
    if (AppEnv.demo) return [prompt];
    final json = await _client.postJson(
      ApiEndpoints.aiCompose,
      data: {'prompt': prompt},
    );
    return responseList(json, 'drafts')
        .map((item) => displayLine(item, const ['recipient', 'city', 'contents']))
        .toList();
  }
}
