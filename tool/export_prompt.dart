import 'dart:convert';
import 'dart:io';

import 'package:delivery_portal/features/masar_ai/domain/shipping_prompt.dart';

// Export from the planner's own sample prices. No model credentials are needed.
void main(List<String> args) {
  final prompts = {
    for (final ar in [true, false])
      (ar ? 'ar' : 'en'): [
        {'role': 'system', 'content': ShippingPrompt.instructions(ar)},
        ...(ar ? ShippingPrompt.arabic : ShippingPrompt.english),
      ],
    for (final ar in [true, false])
      (ar ? 'voice_ar' : 'voice_en'): [
        {
          'role': 'system',
          'content': ShippingPrompt.instructions(ar, voice: true)
        },
      ],
  };
  final file = File('worker/shipping.json');
  final content = '${const JsonEncoder.withIndent('  ').convert(prompts)}\n';
  if (args.contains('--check')) {
    if (file.readAsStringSync().replaceAll('\r\n', '\n') != content) {
      throw StateError(
          'Update the Worker with dart run tool/export_prompt.dart');
    }
  } else {
    file.writeAsStringSync(content);
  }
}
