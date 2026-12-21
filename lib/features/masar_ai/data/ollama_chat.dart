import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/shipping_prompt.dart';

class ChatTurn {
  const ChatTurn(this.question, this.answer);
  final String question;
  final String answer;
}

enum ChatProblem implements Exception {
  offline,
  missingModel,
  timeout,
  invalid
}

class OllamaChat {
  // A separate loopback-only client keeps portal authentication headers out of chat.
  OllamaChat({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static const model = 'qwen3:4b-instruct-2507-q4_K_M';
  static final _endpoint = Uri.parse('http://127.0.0.1:11434/api/chat');
  static const maxInput = 1200;

  Future<String> reply(String prompt, List<ChatTurn> history,
      {required bool arabic}) async {
    if (prompt.trim().isEmpty || prompt.length > maxInput) {
      throw ChatProblem.invalid;
    }
    // The latest message can switch languages independently of the app locale.
    final useArabic = RegExp(r'[ء-ي]').hasMatch(prompt) ||
        (arabic && !RegExp('[a-zA-Z]').hasMatch(prompt));
    final messages = [
      {'role': 'system', 'content': ShippingPrompt.instructions(useArabic)},
      ...(useArabic ? ShippingPrompt.arabic : ShippingPrompt.english),
      for (final turn
          in history.skip(history.length > 3 ? history.length - 3 : 0)) ...[
        {'role': 'user', 'content': turn.question},
        {'role': 'assistant', 'content': turn.answer},
      ],
      {'role': 'user', 'content': prompt},
    ];
    final request = http.Request('POST', _endpoint)
      ..followRedirects = false
      ..headers['Content-Type'] = 'application/json; charset=utf-8'
      ..bodyBytes = utf8.encode(jsonEncode({
        'model': model,
        'stream': false,
        'messages': messages,
        'options': {'temperature': 0.0, 'num_predict': 420, 'num_ctx': 8192}
      }));
    try {
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 150));
      if (response.statusCode == 404) throw ChatProblem.missingModel;
      if (response.statusCode != 200) throw ChatProblem.offline;
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map && data['message'] is Map) {
        final content = data['message']['content'];
        if (content is String &&
            content.trim().isNotEmpty &&
            data['done'] == true &&
            data['done_reason'] != 'length') {
          return content.trim();
        }
      }
      throw ChatProblem.invalid;
    } on TimeoutException {
      throw ChatProblem.timeout;
    } on http.ClientException {
      throw ChatProblem.offline;
    } on FormatException {
      throw ChatProblem.invalid;
    }
  }

  void close() => _client.close();
}
