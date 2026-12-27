import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/env.dart';

class ChatTurn {
  const ChatTurn(this.question, this.answer);
  final String question;
  final String answer;

  Map<String, String> toJson() => {'question': question, 'answer': answer};
}

enum ChatProblem implements Exception {
  offline,
  quota,
  timeout,
  invalid,
  setup
}

abstract interface class ChatApi {
  bool get configured;
  Future<String> reply(String prompt, List<ChatTurn> history,
      {required bool arabic, bool voice = false});
  void close();
}

class CloudChat implements ChatApi {
  // This client must never forward the portal session to the AI service.
  CloudChat({http.Client? client, String url = AppEnv.chatUrl})
      : _client = client ?? http.Client(),
        _endpoint = Uri.tryParse(url);

  final http.Client _client;
  final Uri? _endpoint;
  static const maxInput = 1200;

  @override
  bool get configured {
    final endpoint = _endpoint;
    return endpoint != null &&
        endpoint.scheme == 'https' &&
        endpoint.host.isNotEmpty &&
        endpoint.userInfo.isEmpty &&
        !endpoint.hasQuery &&
        !endpoint.hasFragment;
  }

  @override
  Future<String> reply(String prompt, List<ChatTurn> history,
      {required bool arabic, bool voice = false}) async {
    if (!configured) throw ChatProblem.setup;
    final endpoint = _endpoint!;
    if (prompt.trim().isEmpty || prompt.length > maxInput) {
      throw ChatProblem.invalid;
    }
    final request = http.Request('POST', endpoint.resolve('/chat'))
      ..followRedirects = false
      ..headers['Content-Type'] = 'application/json; charset=utf-8'
      ..bodyBytes = utf8.encode(jsonEncode({
        'prompt': prompt,
        if (voice) 'mode': 'voice',
        'locale': arabic ? 'ar' : 'en',
        'history':
            history.skip(history.length > 3 ? history.length - 3 : 0).toList(),
      }));
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 45));
      switch (response.statusCode) {
        case 200:
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          if (data is Map && data['reply'] is String) {
            final text = (data['reply'] as String).trim();
            if (text.isNotEmpty) return text;
          }
          throw ChatProblem.invalid;
        case 504:
          throw ChatProblem.timeout;
        case 429:
          throw ChatProblem.quota;
        case 400:
        case 413:
        case 422:
          throw ChatProblem.invalid;
        case 401:
        case 403:
        case 404:
          throw ChatProblem.setup;
        default:
          throw ChatProblem.offline;
      }
    } on TimeoutException {
      throw ChatProblem.timeout;
    } on http.ClientException {
      throw ChatProblem.offline;
    } on FormatException {
      throw ChatProblem.invalid;
    }
  }

  @override
  void close() => _client.close();
}
