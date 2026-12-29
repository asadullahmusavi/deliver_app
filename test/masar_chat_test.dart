import 'dart:async';
import 'dart:convert';

import 'package:delivery_portal/core/localization/app_locale_controller.dart';
import 'package:delivery_portal/core/network/api_client.dart';
import 'package:delivery_portal/core/storage/token_storage.dart';
import 'package:delivery_portal/core/theme/app_theme.dart';
import 'package:delivery_portal/features/masar_ai/data/ai_composer_repository.dart';
import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/presentation/masar_ai_screen.dart';
import 'package:delivery_portal/features/masar_ai/presentation/dictation.dart';
import 'package:flutter/material.dart';
import 'package:delivery_portal/features/masar_ai/presentation/chat_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

http.Response answer(String text) =>
    http.Response.bytes(utf8.encode(jsonEncode({'reply': text})), 200);

class _Voice extends VoiceInput {
  @override
  Future<List<String>> locales() async => const [];
  bool allowed = true;
  bool cancelled = false;
  String? language;
  late ValueChanged<String> emit;

  @override
  Future<bool> prepare() async => allowed;

  @override
  Future<void> listen(String locale, ValueChanged<String> update) async {
    language = locale;
    emit = update;
    onListening?.call();
  }

  @override
  Future<void> stop() async => onDone?.call();

  @override
  Future<void> cancel() async {
    cancelled = true;
  }
}

void main() {
  for (final code in ['ar', 'en']) {
    for (final source in [
      'example_order',
      'example_two',
      'example_three',
      'keyboard',
      'mic'
    ]) {
      testWidgets('Masar sends $source once in $code', (tester) async {
        final loc = AppLocaleController();
        await tester.runAsync(() => loc.load(Locale(code)));
        final portal = ApiClient(tokenStorage: TokenStorage());
        addTearDown(portal.close);
        final voice = _Voice();
        final requests = <Map<String, dynamic>>[];
        final reply =
            code == 'ar' ? 'ما مدينة الاستلام؟' : 'Where is the pickup?';
        await tester.pumpWidget(MaterialApp(
            home: Scaffold(
                body: Directionality(
                    textDirection: loc.textDirection,
                    child: MasarAiScreen(
                        loc: loc,
                        repository: AiComposerRepository(portal),
                        createVoice: () => voice,
                        createChat: () =>
                            CloudChat(client: MockClient((request) async {
                              requests.add(
                                  jsonDecode(utf8.decode(request.bodyBytes))
                                      as Map<String, dynamic>);
                              return answer(reply);
                            })))))));
        final prompt =
            loc.tr(source.startsWith('example') ? source : 'example_order');
        if (source.startsWith('example')) {
          final button = find.text(prompt);
          await tester.ensureVisible(button);
          await tester.pumpAndSettle();
          await tester.tap(button);
        } else if (source == 'mic') {
          await tester.tap(find.byTooltip(loc.tr('voice_start')));
          await tester.pumpAndSettle();
          expect(voice.language, code == 'ar' ? 'ar-OM' : 'en-US');
          voice.emit(prompt);
          await tester.tap(find.byTooltip(loc.tr('voice_stop')));
          await tester.pumpAndSettle();
          await tester.tap(find.byTooltip(loc.tr('ai_send')));
        } else {
          await tester.enterText(find.byType(TextField), prompt);
          await tester.testTextInput.receiveAction(TextInputAction.send);
        }
        await tester.pumpAndSettle();
        expect(requests.single['prompt'], prompt);
        expect(requests.single['locale'], code);
        expect(find.text(reply), findsOneWidget);
      });
    }
  }

  test('Permission failure, partial correction and late microphone events',
      () async {
    final input = TextEditingController(text: 'Send');
    final voice = _Voice()..allowed = false;
    final mic = Dictation(input, voice);
    addTearDown(input.dispose);
    addTearDown(mic.dispose);
    await mic.start(false);
    expect(mic.active, isFalse);
    expect(mic.problem, 'voice_access');
    expect(input.text, 'Send');
    voice.allowed = true;
    await mic.start(false);
    expect(voice.language, 'en-US');
    voice.emit('a bag');
    expect(input.text, 'Send a bag');
    voice.emit('a box to Muscat');
    expect(input.text, 'Send a box to Muscat');
    mic.cancel();
    expect(voice.cancelled, isTrue);
    voice.emit('late result');
    expect(input.text, 'Send a box to Muscat');
  });

  test('Prefer installed Arabic dialects and never fall back to English', () {
    expect(speechLocales(true, ['en-US', 'ar_SA', 'ar-EG']).first, 'ar-SA');
    expect(speechLocales(true, ['en-US']).every((id) => id.startsWith('ar')),
        isTrue);
  });

  testWidgets(
      'Multiple phrases survive automatic endings, corrections, and late results',
      (tester) async {
    final input = TextEditingController(text: 'أرسل');
    final voice = _Voice();
    final mic = Dictation(input, voice)..sound = false;
    addTearDown(input.dispose);
    addTearDown(mic.dispose);
    await mic.start(true);
    final lateResult = voice.emit;
    voice.emit('كتاب');
    voice.emit('كتاب إلى مسقط');
    voice.onDone!();
    await tester.pump(const Duration(milliseconds: 350));
    lateResult('قديم');
    voice.emit('وطرد');
    voice.emit('وطرد إلى صور اليوم');
    voice.emit('وطرد إلى صور');
    await mic.stop();
    expect(input.text, 'أرسل كتاب إلى مسقط وطرد إلى صور');
    expect(mic.history, contains('أرسل كتاب إلى مسقط وطرد إلى صور اليوم'));
    mic.restore(mic.history.first);
    expect(input.text, endsWith('اليوم'));
    mic.reset();
    expect(mic.history, isEmpty);
  });

  for (final code in ['ar', 'en']) {
    testWidgets('Separate inline dictation and live voice controls in $code',
        (tester) async {
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(code)));
      final portal = ApiClient(tokenStorage: TokenStorage());
      addTearDown(portal.close);
      final voice = _Voice();
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 740);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Directionality(
                  textDirection: loc.textDirection,
                  child: MasarAiScreen(
                      loc: loc,
                      repository: AiComposerRepository(portal),
                      createVoice: () => voice,
                      createChat: () => CloudChat(
                          url: 'https://example.org',
                          client: MockClient((_) async => answer('OK'))))))));
      final talk = find.byTooltip(loc.tr('ai_talk'));
      final mic = find.byTooltip(loc.tr('voice_start'));
      final field = find.byType(TextField);
      expect(talk, findsOneWidget);
      final x = tester.getCenter(mic).dx;
      expect(
          code == 'en'
              ? x > tester.getCenter(field).dx && x < tester.getCenter(talk).dx
              : x < tester.getCenter(field).dx && x > tester.getCenter(talk).dx,
          isTrue);
      await tester.tap(mic);
      await tester.pumpAndSettle();
      expect(talk, findsNothing);
      voice.emit('Muscat');
      await tester.tap(find.byTooltip(loc.tr('voice_stop')));
      await tester.pumpAndSettle();
      expect(talk, findsOneWidget);
      await tester.tap(find.byTooltip(loc.tr('ai_send')));
      await tester.pumpAndSettle();
      expect(find.text('OK'), findsOneWidget);
      expect(talk, findsOneWidget);
      tester.view.physicalSize = const Size(1100, 800);
      await tester.pumpAndSettle();
      expect(find.text(loc.tr('ai_talk')), findsOneWidget);
    });
  }

  testWidgets('Arabic dictation on English UI, then one Send button',
      (tester) async {
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('en')));
    final portal = ApiClient(tokenStorage: TokenStorage());
    addTearDown(portal.close);
    final voice = _Voice();
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MasarAiScreen(
                loc: loc,
                repository: AiComposerRepository(portal),
                createVoice: () => voice))));
    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(loc.tr('voice_start')));
    await tester.pumpAndSettle();
    expect(voice.language, 'ar-OM');
    voice.emit('توصيل إلى صلالة');
    await tester.tap(find.byTooltip(loc.tr('voice_stop')));
    await tester.pumpAndSettle();
    expect(find.byTooltip(loc.tr('voice_start')), findsNothing);
    expect(find.byTooltip(loc.tr('ai_send')), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).textDirection,
        TextDirection.rtl);
  });

  testWidgets('Android intermediate and cumulative phrases stay in one draft',
      (tester) async {
    final input = TextEditingController(text: 'Send');
    final voice = _Voice();
    final mic = Dictation(input, voice)..sound = false;
    addTearDown(input.dispose);
    addTearDown(mic.dispose);
    await mic.start(true);
    voice.onError!('error_language_unavailable');
    await tester.pump(const Duration(milliseconds: 350));
    expect(voice.language, 'ar-SA');
    voice.emit('طرد');
    voice.onSegment!();
    voice.emit('إلى صور');
    expect(input.text, 'Send طرد إلى صور');
    voice.emit('طرد إلى مسقط');
    expect(input.text, 'Send طرد إلى مسقط');
    await mic.stop();
    expect(mic.active, isFalse);
  });

  for (final lang in ['en', 'ar']) {
    testWidgets(
        'Hold to dictate, release to review or slide to discard in $lang',
        (tester) async {
      final loc = AppLocaleController();
      await tester.runAsync(() => loc.load(Locale(lang)));
      final portal = ApiClient(tokenStorage: TokenStorage());
      addTearDown(portal.close);
      final voice = _Voice();
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Directionality(
                  textDirection: loc.textDirection,
                  child: MasarAiScreen(
                      loc: loc,
                      repository: AiComposerRepository(portal),
                      createVoice: () => voice)))));
      final field = find.byType(TextField);
      await tester.enterText(field, 'Send');
      await tester.pumpAndSettle();
      Future<TestGesture> hold() async {
        final gesture = await tester
            .startGesture(tester.getCenter(find.byTooltip(loc.tr('ai_send'))));
        await tester.pump(const Duration(milliseconds: 650));
        await tester.pump();
        return gesture;
      }

      final first = await hold();
      voice.emit('a book');
      voice.onLevel?.call(.75);
      await tester.pump();
      expect(find.text('Send a book'), findsOneWidget);
      expect(field, findsNothing);
      await first.up();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, 'Send a book');
      final second = await hold();
      voice.emit('to Salalah');
      await second.moveBy(Offset(lang == 'ar' ? 100 : -100, 0));
      await tester.pump();
      expect(find.text(loc.tr('voice_release')), findsOneWidget);
      await second.up();
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(field).controller!.text, 'Send a book');
      expect(voice.cancelled, isTrue);
    });
  }

  testWidgets('Arabic live dictation waits for review and explicit send',
      (tester) async {
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('ar')));
    final portal = ApiClient(tokenStorage: TokenStorage());
    addTearDown(portal.close);
    final voice = _Voice();
    var sent = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Directionality(
                textDirection: TextDirection.rtl,
                child: MasarAiScreen(
                    loc: loc,
                    repository: AiComposerRepository(portal),
                    createVoice: () => voice,
                    createChat: () => CloudChat(
                        url: 'https://example.org',
                        client: MockClient((_) async {
                          sent++;
                          return answer('تم');
                        })))))));
    final field = find.byType(TextField);
    expect(find.byTooltip(loc.tr('ai_send')), findsNothing);
    await tester.tap(find.byTooltip(loc.tr('voice_start')));
    await tester.pumpAndSettle();
    expect(voice.language, 'ar-OM');
    voice.emit('أرسل كتب');
    await tester.pump();
    expect(find.text('أرسل كتب'), findsOneWidget);
    voice.emit('أرسل كتب إلى مسقط');
    await tester.pump();
    expect(find.text('أرسل كتب إلى مسقط'), findsOneWidget);
    await tester.tap(find.byTooltip(loc.tr('voice_stop')));
    await tester.pumpAndSettle();
    expect(sent, 0);
    await tester.enterText(field, 'أرسل كتب إلى صور');
    await tester.tap(find.byTooltip(loc.tr('ai_send')));
    await tester.pumpAndSettle();
    expect(sent, 1);
  });

  test('Missing or insecure cloud endpoints send nothing', () async {
    for (final url in ['', 'http://example.org', 'https://user@example.org']) {
      final api = CloudChat(
          url: url,
          client: MockClient((_) async => fail('Unexpected request')));
      addTearDown(api.close);
      await expectLater(
          api.reply('test', [], arabic: false), throwsA(ChatProblem.setup));
    }
  });

  testWidgets('Send, read and clear an Arabic reply on a phone',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final loc = AppLocaleController();
    await tester.runAsync(() => loc.load(const Locale('ar')));
    final portal = ApiClient(tokenStorage: TokenStorage());
    addTearDown(portal.close);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: MasarAiScreen(
            loc: loc,
            repository: AiComposerRepository(portal),
            createChat: () => CloudChat(
              url: 'https://example.org',
              client: MockClient((_) async => answer('ما مدينة الإرسال؟')),
            ),
          ),
        ),
      ),
    ));
    await tester.enterText(find.byType(TextField), 'أرسل كتباً إلى صور');
    await tester.pump();
    await tester.tap(find.byTooltip(loc.tr('ai_send')));
    await tester.pumpAndSettle();
    expect(find.text('ما مدينة الإرسال؟'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'نص لم أرسله');
    await tester.tap(find.byTooltip(loc.tr('ai_reset')));
    await tester.pumpAndSettle();
    expect(find.text(loc.tr('ai_reset_detail')), findsOneWidget);
    await tester.tap(find.text(loc.tr('ai_keep_chat')));
    await tester.pumpAndSettle();
    expect(find.text('ما مدينة الإرسال؟'), findsOneWidget);
    expect(find.text('نص لم أرسله'), findsOneWidget);
    await tester.tap(find.byTooltip(loc.tr('ai_reset')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(loc.tr('ai_clear_chat')));
    await tester.pumpAndSettle();
    expect(find.text('نص لم أرسله'), findsNothing);
    expect(find.text('ما مدينة الإرسال؟'), findsNothing);
    expect(find.text(loc.tr('ai_greeting')), findsOneWidget);
  });

  test(
      'Cloud API receives limited context and Arabic without portal credentials',
      () async {
    final api = CloudChat(
        url: 'https://example.org',
        client: MockClient((request) async {
          expect(request.url.toString(), 'https://example.org/chat');
          expect(request.headers.containsKey('Authorization'), isFalse);
          final body = jsonDecode(utf8.decode(request.bodyBytes));
          final history = body['history'] as List;
          expect(body.keys, unorderedEquals(['locale', 'prompt', 'history']));
          expect(body['prompt'], 'إلى صور');
          expect(body['locale'], 'ar');
          expect(history.length, 3);
          expect(history.last['answer'], 'answer4');
          expect(history.first['question'], 'question2');
          return answer('مسودة إلى صور');
        }));
    addTearDown(api.close);
    expect(
        await api.reply('إلى صور',
            [for (int i = 0; i < 5; i++) ChatTurn('question$i', 'answer$i')],
            arabic: true),
        'مسودة إلى صور');
  });

  test('Prevent duplicate requests, retry after quota limit and clear context',
      () async {
    var requests = 0;
    final controller = ChatController(CloudChat(
        url: 'https://example.org',
        client: MockClient((_) async {
          if (++requests == 1) return http.Response('{}', 429);
          return answer('A draft');
        })));
    addTearDown(controller.dispose);
    final first = controller.send('Books', arabic: false);
    await controller.send('Extra', arabic: false);
    await first;
    expect(requests, 1);
    expect(controller.problem, ChatProblem.quota);
    expect(controller.turns, isEmpty);
    await controller.send('Books', arabic: false);
    expect(controller.turns.single.answer, 'A draft');
    controller.clear();
    expect(controller.turns, isEmpty);
    expect(controller.pending, isNull);
  });

  test('Reject malformed replies and avoid late notifications', () async {
    final api = CloudChat(
        url: 'https://example.org',
        client: MockClient((_) async => http.Response('bad', 200)));
    addTearDown(api.close);
    await expectLater(
        api.reply('a', [], arabic: false), throwsA(ChatProblem.invalid));
    final pending = Completer<http.Response>();
    final controller = ChatController(CloudChat(
        url: 'https://example.org', client: MockClient((_) => pending.future)));
    final task = controller.send('test', arabic: false);
    controller.dispose();
    pending.complete(answer('late'));
    await task;
    expect(controller.turns, isEmpty);
  });
}
