import 'dart:math' as math;
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// A short two-tone beep played inside the app.
///
/// Android's [SystemSoundType.alert] makes no sound, and a notification's
/// own sound is often swallowed while this app is the one on screen. This
/// player is what "Beep only" uses in those moments. The same tones are
/// bundled for the notification itself, so a beep still sounds when the
/// app is closed.
class BeepPlayer {
  BeepPlayer._();

  static final BeepPlayer instance = BeepPlayer._();

  AudioPlayer? _player;
  Uint8List? _wav;

  Future<void> play() async {
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.play(
        BytesSource(_wav ??= _buildWav(), mimeType: 'audio/wav'),
      );
    } catch (e) {
      debugPrint('BeepPlayer: play failed: $e');
    }
  }

  /// 16-bit mono PCM: a higher tone, a short gap, then a brighter one.
  static Uint8List _buildWav() {
    const rate = 22050;
    final pcm = Int16List.fromList([
      ..._tone(rate, 880, 0.16),
      ...List<int>.filled((rate * 0.04).round(), 0),
      ..._tone(rate, 1175, 0.20),
    ]);
    final data = ByteData(pcm.length * 2);
    for (var i = 0; i < pcm.length; i++) {
      data.setInt16(i * 2, pcm[i], Endian.little);
    }
    final body = data.buffer.asUint8List();
    final header = ByteData(44);
    void str(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        header.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    header.setUint32(4, 36 + body.length, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    header.setUint32(16, 16, Endian.little);
    header.setUint16(20, 1, Endian.little);
    header.setUint16(22, 1, Endian.little);
    header.setUint32(24, rate, Endian.little);
    header.setUint32(28, rate * 2, Endian.little);
    header.setUint16(32, 2, Endian.little);
    header.setUint16(34, 16, Endian.little);
    str(36, 'data');
    header.setUint32(40, body.length, Endian.little);
    return Uint8List.fromList([...header.buffer.asUint8List(), ...body]);
  }

  static List<int> _tone(int rate, double freq, double seconds) {
    final n = (rate * seconds).round();
    return [
      for (var i = 0; i < n; i++)
        (math.sin(2 * math.pi * freq * i / rate) *
                0.75 *
                math.min(1, math.min(i / 180, (n - i) / 300)) *
                32767)
            .round(),
    ];
  }
}
