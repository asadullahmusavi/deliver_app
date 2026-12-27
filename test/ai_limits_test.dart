import 'package:delivery_portal/core/config/env.dart';
import 'package:delivery_portal/core/error/app_exception.dart';
import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/features/masar_ai/data/ai_composer_repository.dart';
import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/data/portal_chat.dart';
import 'package:delivery_portal/features/masar_ai/presentation/masar_ai_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Api extends Fake implements ApiClient {
  int requests = 0;
  int? failure;

  @override
  Future<Map<String, dynamic>> postJson(String path, {Object? data}) async {
    requests++;
    if (failure != null) {
      throw AppException(message: 'Try again', statusCode: failure);
    }
    return {
      'drafts': ['Sample']
    };
  }
}

void main() {
  final allowed = 'ب' * CloudChat.maxInput;
  final oversized = '$allowed!';

  test('Draft requests enforce the same limit as chat before sending', () async {
    final client = _Api();
    final repository = AiComposerRepository(client);
    expect(await repository.composeOrders(allowed), ['Sample']);
    await expectLater(
        repository.composeOrders(oversized), throwsA(ChatProblem.invalid));
    expect(client.requests, 1);
  });

  test('Temporary service failures and timeouts are distinct from setup',
      () async {
    final client = _Api();
    final chat = PortalChat(client);
    for (final entry in {
      503: ChatProblem.offline,
      504: ChatProblem.timeout,
      404: ChatProblem.setup,
    }.entries) {
      client.failure = entry.key;
      await expectLater(
          chat.reply('Test', [], arabic: false), throwsA(entry.value));
    }
  });

  testWidgets('Prompt length and provider notice appear before sending',
      (tester) async {
    final client = _Api();
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MasarAiScreen(
                repository: AiComposerRepository(client),
                createChat: () => PortalChat(client),
                loc: loc))));
    expect(find.text(loc.tr('ai_context')), findsOneWidget);
    final field = find.byType(TextField);
    await tester.enterText(field, oversized);
    await tester.pumpAndSettle();
    expect(find.textContaining(loc.tr('voice_limit')), findsOneWidget);
    expect(find.textContaining('1201/1200'), findsOneWidget);
    await tester.testTextInput.receiveAction(TextInputAction.send);
    await tester.pump();
    expect(client.requests, 0);
    expect(tester.widget<TextField>(field).controller!.text, oversized);
    await tester.enterText(field, allowed);
    await tester.pumpAndSettle();
    expect(find.textContaining('1200/1200'), findsOneWidget);
    if (!AppEnv.useChat) {
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(client.requests, 1);
    }
  });
}
