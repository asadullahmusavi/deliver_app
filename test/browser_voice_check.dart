// Run with flutter test --platform chrome test/browser_voice_check.dart
@TestOn('browser')
library;

import 'dart:js_interop';
import 'package:delivery_portal/features/masar_ai/presentation/voice_input_web.dart';
import 'package:flutter_test/flutter_test.dart';

@JS('eval')
external JSAny? _eval(JSString script);

void main() {
  for (final standard in [true, false]) {
    test(
        'Web speech final flags, corrections and cancellation (standard=$standard)',
        () async {
      final name = standard ? 'SpeechRecognition' : 'webkitSpeechRecognition';
      _eval('''
      window.savedStandard = window.SpeechRecognition;
      if (!$standard) delete window.SpeechRecognition;
      window.savedRecognition = window.$name;
      window.$name = class {
        start() { window.rec = this; }
        stop() { this.onend(new Event("end")); }
        abort() { this.stop(); }
        emit(text, isFinal) {
          this.onresult({results: {length: 1, item: () => ({
            length: 1, isFinal, item: () => ({transcript: text})
          })}});
        }
      };
      '''
          .toJS);
      addTearDown(() {
        _eval('''
        if (window.savedRecognition) window.$name = window.savedRecognition;
        else delete window.$name;
        delete window.rec;
        delete window.savedRecognition;
        if (window.savedStandard) window.SpeechRecognition = window.savedStandard;
        delete window.savedStandard;
        '''
            .toJS);
      });
      final input = platformVoiceInput();
      expect(await input.prepare(), isTrue);
      final words = <String>[];
      var finals = 0;
      var done = 0;
      input.onFinal = () => finals++;
      input.onDone = () => done++;
      for (final locale in ['ar-OM', 'en-US']) {
        await input.listen(locale, words.add);
        expect((_eval('rec.lang'.toJS) as JSString).toDart, locale);
        final phrase = locale == 'ar-OM' ? 'إلى مسقط' : 'to Muscat';
        _eval('rec.emit("...",false)'.toJS);
        expect(finals, done);
        _eval('rec.emit("$phrase",true)'.toJS);
        expect(words.last, phrase);
        expect(finals, done + 1);
        await input.stop();
        expect(done, finals);
        await input.listen(locale, words.add);
        await input.cancel();
        _eval('rec.emit("stale",true)'.toJS);
        expect(words.last, phrase);
        expect(done, finals);
      }
    });
  }
}
