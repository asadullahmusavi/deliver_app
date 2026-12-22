import 'dart:async';
import 'dart:js_interop';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// Web Speech supplies words but no volume. Analyse a short window in memory,
/// without connecting to speakers, storing audio or sending it to Masar.
class BrowserMeter {
  web.MediaStream? _stream;
  web.AudioContext? _audio;
  Timer? _timer;
  int _generation = 0;

  Future<void> start(void Function(double) sample) async {
    final generation = ++_generation;
    try {
      final stream = await web.window.navigator.mediaDevices
          .getUserMedia(web.MediaStreamConstraints(audio: true.toJS))
          .toDart;
      if (generation != _generation) {
        _release(stream);
        return;
      }
      _stream = stream;
      final context = _audio = web.AudioContext();
      final analyser = context.createAnalyser()..fftSize = 1024;
      context.createMediaStreamSource(stream).connect(analyser);
      final buffer = Float32List(analyser.fftSize).toJS;
      _timer = Timer.periodic(const Duration(milliseconds: 75), (_) {
        analyser.getFloatTimeDomainData(buffer);
        final data = buffer.toDart;
        var energy = 0.0;
        for (final value in data) {
          energy += value * value;
        }
        sample(
            (math.sqrt(energy / data.length) * 12).clamp(0.0, 1.0).toDouble());
      });
    } catch (_) {
      // A blocked audio analyser must never prevent transcription.
      if (generation == _generation) stop();
    }
  }

  void _release(web.MediaStream stream) {
    for (final track in stream.getTracks().toDart) {
      track.stop();
    }
  }

  void stop() {
    _generation++;
    _timer?.cancel();
    if (_stream != null) _release(_stream!);
    _stream = null;
    _audio?.close();
    _audio = null;
  }
}
