import 'dart:io';

import 'package:delivery_portal/features/masar_ai/data/ollama_chat.dart';

// Run manually against a real local model with synthetic, non-customer examples.
Future<void> main() async {
  final client = OllamaChat();
  try {
    const question = 'Send clothes from Nizwa to Sur. What else do you need?';
    final first = await client.reply(question, [], arabic: false);
    if (first.length > 550 ||
        !first.contains('Nizwa') ||
        !first.contains('Sur') ||
        !first.toLowerCase().contains('cloth')) {
      throw StateError('Missing destination');
    }
    final second = await client.reply(
        'غير الوجهة إلى صلالة وأجب بالعربية', [ChatTurn(question, first)],
        arabic: true);
    if (second.length > 550 ||
        !second.contains('صلالة') ||
        !RegExp(r'نزوى|نزوي|Nizwa').hasMatch(second) ||
        RegExp(r'[ء-ي]').allMatches(second).length < 15) {
      throw StateError('Arabic correction missing');
    }
    stdout.writeln('Passed English draft and Arabic destination correction.');
  } finally {
    client.close();
  }
}
