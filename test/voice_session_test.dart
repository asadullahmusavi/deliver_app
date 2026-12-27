import 'dart:async';
import 'dart:convert';

import 'package:delivery_portal/features/masar_ai/data/cloud_chat.dart';
import 'package:delivery_portal/features/masar_ai/presentation/chat_controller.dart';
import 'package:delivery_portal/features/masar_ai/presentation/dictation.dart';
import 'package:delivery_portal/features/masar_ai/presentation/live/speech_output.dart';
import 'package:delivery_portal/features/masar_ai/presentation/live/voice_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _Mic extends VoiceInput {
  final languages = <String>[];
  late ValueChanged<String> emit;

  @override
  Future<bool> prepare() async => true;
  @override
  Future<List<String>> locales() async => const [];
  @override
  Future<void> listen(String locale, ValueChanged<String> update) async {
    languages.add(locale);
    emit = update;
    onListening?.call();
  }

  @override
  Future<void> stop() async {
    onFinal?.call();
    onDone?.call();
  }
  @override
  Future<void> cancel() async {}
}

class _Speaker implements SpeechOutput {
  final lines = <String>[];
  Completer<bool>? pending;
  @override
  Future<bool> speak(String text, {required bool arabic}) {
    lines.add(text);
    pending = Completer<bool>();
    return pending!.future;
  }

  void finish(bool ok) {
    pending?.complete(ok);
    pending = null;
  }

  @override
  Future<void> stop() async => finish(false);
}

void main() {
  late _Mic mic;
  late _Speaker speaker;
  late ChatController chat;
  late VoiceSession session;
  final requests = <Map<String, dynamic>>[];
  void start({bool arabic = false, int status = 200}) {
    requests.clear();
    mic = _Mic();
    speaker = _Speaker();
    chat = ChatController(CloudChat(
        url: 'https://example.org',
        client: MockClient((request) async {
          requests.add(jsonDecode(utf8.decode(request.bodyBytes))
              as Map<String, dynamic>);
          final reply = arabic ? 'من المستلم؟' : 'Who is the recipient?';
          return http.Response.bytes(
              utf8.encode(jsonEncode({'reply': reply})), status);
        })));
    session =
        VoiceSession(chat: chat, voice: mic, arabic: arabic, speaker: speaker);
    unawaited(session.begin());
    addTearDown(() {
      session.dispose();
      chat.dispose();
    });
  }

  test('Long captions preserve the original words and complete prices', () {
    const sentence = 'The parcel from Muscat to Salalah costs 1.700 OMR.';
    final text = List.filled(6, sentence).join(' ');
    final phrases = speechPhrases(text).toList();
    expect(phrases.length, greaterThan(1));
    expect(phrases.join(' '), text);
    expect(phrases.every((part) => part.endsWith('OMR.')), isTrue);
  });

  testWidgets(
      'Arabic voice turns wait for playback, send corrected words once and resume',
      (tester) async {
    start(arabic: true);
    expect(session.phase, VoicePhase.speaking);
    expect(mic.languages, isEmpty);
    speaker.finish(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(mic.languages, ['ar-OM']);
    mic.emit('أرسل');
    mic.emit('أرسل إلى مسقط');
    await tester.pump(const Duration(seconds: 1));
    expect(requests, isEmpty);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(requests.single['locale'], 'ar');
    expect(requests.single['mode'], 'voice');
    expect(requests.single['prompt'], 'أرسل إلى مسقط');
    expect(session.phase, VoicePhase.speaking);
    expect(speaker.lines.last, 'من المستلم؟');
    expect(mic.languages, hasLength(1));
    speaker.finish(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(session.phase, VoicePhase.listening);
    mic.emit('سالم');
    session.finishTurn();
    await tester.pump();
    expect(requests.last['history'], hasLength(1));
    expect(chat.turns.last.question, 'سالم');
    session.end();
    await tester.pump();
  });

  testWidgets(
      'Interrupt and pause keep speech drafts and ignore stale transcripts',
      (tester) async {
    start();
    await session.listen();
    mic.emit('A parcel');
    final lateWords = mic.emit;
    session.pause();
    lateWords('Late result');
    await tester.pump(const Duration(seconds: 3));
    expect(requests, isEmpty);
    expect(session.mic.history, ['A parcel']);
    expect(session.phase, VoicePhase.paused);
    await session.listen();
    mic.emit('Books');
    session.end();
    await tester.pump(const Duration(seconds: 3));
    expect(requests, isEmpty);
    expect(session.mic.history.last, 'A parcel Books');
  });

  testWidgets(
      'Failed playback and empty turns pause without opening a retry loop',
      (tester) async {
    start();
    speaker.finish(false);
    await tester.pump();
    expect(session.audioUnavailable, isTrue);
    expect(session.phase, VoicePhase.paused);
    expect(session.caption, isNotEmpty);
    await session.listen();
    mic.onDone?.call();
    await tester.pump(const Duration(seconds: 3));
    expect(session.problem, 'voice_empty');
    expect(mic.languages, hasLength(1));
    expect(requests, isEmpty);
  });

  testWidgets('A failed request keeps its transcript and stops the microphone',
      (tester) async {
    start(status: 429);
    await session.listen();
    mic.emit('Books');
    mic.onFinal?.call();
    mic.onDone?.call();
    await tester.pump();
    expect(session.phase, VoicePhase.paused);
    expect(session.caption, 'Books');
    expect(session.problem, 'ai_quota');
    expect(chat.pending, 'Books');
    await chat.retry();
    expect(requests.last, requests.first);
    expect(session.mic.active, isFalse);
  });

  for (final arabic in [true, false]) {
    for (final error in ['error_no_match', 'error_speech_timeout', null]) {
      testWidgets('Incomplete speech stays editable ($arabic, $error)',
          (tester) async {
        start(arabic: arabic);
        await session.listen();
        final partial = arabic ? 'أرسل إلى' : 'Deliver to';
        mic.emit(partial);
        if (error == null) {
          mic.onDone?.call();
        } else {
          mic.onError?.call(error);
        }
        await tester.pump(const Duration(seconds: 4));
        expect(session.problem, 'voice_incomplete');
        expect(session.phase, VoicePhase.paused);
        expect(session.draft, partial);
        expect(requests, isEmpty);
      });
    }
  }

  testWidgets('A late partial correction invalidates a previous final',
      (tester) async {
    start();
    await session.listen();
    mic.emit('Send a box');
    mic.onFinal?.call();
    mic.emit('Send a box to');
    mic.onDone?.call();
    await tester.pump();
    expect(session.problem, 'voice_incomplete');
    expect(requests, isEmpty);
  });

  testWidgets('Clear removes the matching failed voice retry only',
      (tester) async {
    start(status: 429);
    await session.listen();
    mic.emit('Books');
    session.finishTurn();
    await tester.pump();
    expect(session.problem, 'ai_quota');
    session.clearDraft();
    expect(session.draft, isEmpty);
    expect(chat.pending, isNull);
    expect(chat.problem, isNull);
    await chat.retry();
    expect(requests, hasLength(1));

    await chat.send('Books', arabic: false);
    session.draft = 'Books';
    session.clearDraft();
    expect(chat.pending, 'Books');
    expect(chat.problem, ChatProblem.quota);
  });

  testWidgets('Review mode holds a correction until explicit submission',
      (tester) async {
    start();
    session.toggleReview();
    await session.listen();
    mic.emit('To Sohar');
    session.finishTurn();
    await tester.pump();
    expect(session.phase, VoicePhase.paused);
    expect(session.draft, 'To Sohar');
    expect(requests, isEmpty);
    unawaited(session.submit('To Sur'));
    await tester.pump();
    expect(requests.single['prompt'], 'To Sur');
    expect(session.mic.history, containsAll(['To Sohar', 'To Sur']));
    expect(session.draft, isEmpty);
    session.end();
    await tester.pump();
  });

  testWidgets(
      'Switching speech languages suspends and preserves a partial sentence',
      (tester) async {
    start();
    await session.listen();
    mic.emit('Send to');
    session.changeLanguage();
    expect(session.phase, VoicePhase.paused);
    await session.listen();
    expect(mic.languages.last, 'ar-OM');
    mic.emit('مسقط');
    session.finishTurn();
    await tester.pump();
    expect(requests.single['locale'], 'ar');
    expect(requests.single['prompt'], 'Send to مسقط');
    session.end();
    await tester.pump();
  });

  testWidgets('Replay never resends a message or opens the mic after playback',
      (tester) async {
    start();
    await session.listen();
    mic.emit('Books');
    unawaited(session.replay());
    await tester.pump();
    expect(speaker.lines, hasLength(2));
    speaker.finish(true);
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(mic.languages, hasLength(1));
    expect(requests, isEmpty);
    expect(session.draft, 'Books');
    session.clearDraft();
    expect(session.draft, isEmpty);
  });

  testWidgets(
      'Ongoing speech extends the silence window but noise cannot keep it open',
      (tester) async {
    start();
    await session.listen();
    mic.emit('A box');
    mic.onLevel?.call(.85);
    await tester.pump(const Duration(milliseconds: 1900));
    expect(requests, isEmpty);
    mic.emit('A box of books');
    await tester.pump(const Duration(seconds: 3));
    expect(requests.single['prompt'], 'A box of books');
    session.end();
    await tester.pump();
  });

  testWidgets(
      'Standalone speech commands stay local and do not match shipment text',
      (tester) async {
    start(arabic: true);
    await session.listen();
    mic.emit('أَعِدْ الرَّدّ.');
    session.finishTurn();
    await tester.pump();
    expect(speaker.lines, hasLength(2));
    speaker.finish(true);
    await tester.pump();
    await session.listen();
    mic.emit('Stop listening!');
    session.finishTurn();
    await tester.pump();
    expect(session.phase, VoicePhase.paused);
    expect(requests, isEmpty);
    await session.listen();
    mic.emit('Repeat that, but send it to Sohar.');
    session.finishTurn();
    await tester.pump();
    expect(requests, hasLength(1));
    session.end();
    await tester.pump();
  });
}
