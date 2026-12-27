import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/response_list.dart';
import 'cloud_chat.dart';

class AiComposerRepository {
  AiComposerRepository(this._client);
  final ApiClient _client;

  Future<List<String>> composeOrders(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty || trimmed.length > CloudChat.maxInput) {
      throw ChatProblem.invalid;
    }
    final json = await _client.postJson(
      ApiEndpoints.aiCompose,
      data: {'prompt': trimmed},
    );
    return responseList(json, 'drafts')
        .map((item) => displayLine(item, const ['recipient', 'city', 'contents']))
        .toList();
  }
}
