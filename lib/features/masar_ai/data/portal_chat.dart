import '../../../core/error/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import 'cloud_chat.dart';

/// Authenticated chat via Laravel. The portal owns the shared client.
class PortalChat implements ChatApi {
  const PortalChat(this._client);
  final ApiClient _client;

  @override
  bool get configured => true;

  @override
  Future<String> reply(String prompt, List<ChatTurn> history,
      {required bool arabic, bool voice = false}) async {
    if (prompt.trim().isEmpty || prompt.length > CloudChat.maxInput) {
      throw ChatProblem.invalid;
    }
    try {
      final data = await _client.postJson(ApiEndpoints.chat, data: {
        'prompt': prompt,
        'locale': arabic ? 'ar' : 'en',
        if (voice) 'mode': 'voice',
        'history': history
            .skip(history.length > 3 ? history.length - 3 : 0)
            .map((pair) => pair.toJson())
            .toList(),
      });
      final text = data['reply'];
      if (text is! String || text.trim().isEmpty) throw ChatProblem.invalid;
      return text.trim();
    } on AppException catch (e) {
      if (e.code == 'receiveTimeout' || e.code == 'connectionTimeout') {
        throw ChatProblem.timeout;
      }
      throw switch (e.statusCode) {
        429 => ChatProblem.quota,
        400 || 413 || 422 => ChatProblem.invalid,
        404 => ChatProblem.setup,
        504 => ChatProblem.timeout,
        _ => ChatProblem.offline,
      };
    }
  }

  @override
  void close() {}
}
