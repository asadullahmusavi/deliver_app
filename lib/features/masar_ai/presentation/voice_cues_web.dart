import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Brief, softly enveloped tones. No audio assets or network requests.
Future<void> playCue(String cue) async {
  web.AudioContext? context;
  try {
    final audio = context = web.AudioContext();
    final tone = audio.createOscillator();
    final gain = audio.createGain();
    final now = audio.currentTime;
    final pitch = switch (cue) {
      'start' => (470, 710),
      'stop' => (680, 460),
      'send' => (620, 940),
      _ => (400, 300),
    };
    tone.frequency.setValueAtTime(pitch.$1, now);
    tone.frequency.exponentialRampToValueAtTime(pitch.$2, now + .1);
    gain.gain.setValueAtTime(.001, now);
    gain.gain.linearRampToValueAtTime(.09, now + .012);
    gain.gain.exponentialRampToValueAtTime(.001, now + .12);
    tone.connect(gain);
    gain.connect(audio.destination);
    tone.start(now);
    tone.stop(now + .13);
    await Future<void>.delayed(const Duration(milliseconds: 180));
  } catch (_) {
    // Browser autoplay policies may suppress sound.
  } finally {
    await context?.close().toDart;
  }
}
