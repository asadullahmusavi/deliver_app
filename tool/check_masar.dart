import 'dart:io';

import 'package:delivery_portal/features/masar_ai/data/ollama_chat.dart';

// Run manually against a real local model with synthetic, non-customer examples.
Future<void> main() async {
  final client = OllamaChat();
  try {
    const question = 'Send clothes from Nizwa to Sur. What else do you need?';
    final first = await client.reply(question, [], arabic: false);
    stdout.writeln('ANSWER=$first');
    if (!first.toLowerCase().contains('sur')) {
      throw StateError('Missing destination');
    }
    final second = await client.reply(
        'غير الوجهة إلى صلالة وأجب بالعربية', [ChatTurn(question, first)],
        arabic: true);
    stdout.writeln('ANSWER=$second');
    if (!second.contains('صلالة')) {
      throw StateError('Arabic correction missing');
    }
  } finally {
    client.close();
  }
}
