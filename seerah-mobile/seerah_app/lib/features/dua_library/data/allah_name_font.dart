import 'dart:typed_data';
import 'dart:ui' show loadFontFromList;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_theme_provider.dart';
import '../../../core/theme/theme_options.dart';

/// The bundled Quran face paints the dots on the letters gold. This loads
/// a copy whose dots use the current theme's accent, so a pink theme gets
/// pink dots and the gold theme keeps gold ones.
final allahNameFontProvider = FutureProvider<String>((ref) async {
  final id = ref.watch(appThemeProvider);
  final theme = themeById(id);
  return _familyFor(theme.accent, theme.background);
});

const _asset = 'assets/fonts/AmiriQuranGold.ttf';
final _loaded = <int, String>{};
ByteData? _source;

/// Same blues as the Quran face: bright on a dark page, navy on a light one.
const _brightRecitationBlue = 0xFF6EBEFF;
const _deepRecitationBlue = 0xFF336699;

Future<String> _familyFor(Color accent, Color background) async {
  final key = Object.hash(accent.toARGB32(), background.toARGB32());
  final cached = _loaded[key];
  if (cached != null) return cached;
  _source ??= await rootBundle.load(_asset);
  final bytes = Uint8List.fromList(_source!.buffer.asUint8List());
  final bg = background.toARGB32();
  final r = (bg >> 16) & 0xFF;
  final g = (bg >> 8) & 0xFF;
  final b = bg & 0xFF;
  final darkPage = 0.2126 * r + 0.7152 * g + 0.0722 * b < 140;
  _paintLetterDots(
    bytes,
    accent.toARGB32(),
    darkPage ? _brightRecitationBlue : _deepRecitationBlue,
  );
  final family = 'Amiri Names $key';
  await loadFontFromList(bytes, fontFamily: family);
  _loaded[key] = family;
  return family;
}

/// Palette entry 0 is the letter dots. Entry 3 is the blue recitation
/// marks. Both are stored blue, green, red, alpha.
void _paintLetterDots(Uint8List bytes, int dotArgb, int markArgb) {
  final data = ByteData.sublistView(bytes);
  final numTables = data.getUint16(4);
  var cpal = -1;
  for (var i = 0; i < numTables; i++) {
    final base = 12 + i * 16;
    final tag = String.fromCharCodes([
      data.getUint8(base),
      data.getUint8(base + 1),
      data.getUint8(base + 2),
      data.getUint8(base + 3),
    ]);
    if (tag == 'CPAL') {
      cpal = data.getUint32(base + 8);
      break;
    }
  }
  if (cpal < 0) return;
  final records = cpal + data.getUint32(cpal + 8);
  _write(data, records, dotArgb);
  _write(data, records + 12, markArgb);
}

void _write(ByteData data, int at, int argb) {
  data.setUint8(at, argb & 0xFF);
  data.setUint8(at + 1, (argb >> 8) & 0xFF);
  data.setUint8(at + 2, (argb >> 16) & 0xFF);
  data.setUint8(at + 3, (argb >> 24) & 0xFF);
}
