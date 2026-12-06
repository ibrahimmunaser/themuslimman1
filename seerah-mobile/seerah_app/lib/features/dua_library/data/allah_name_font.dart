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
  return _familyFor(themeById(id).accent);
});

const _asset = 'assets/fonts/AmiriQuranGold.ttf';
final _loaded = <int, String>{};
ByteData? _source;

Future<String> _familyFor(Color accent) async {
  final key = accent.toARGB32();
  final cached = _loaded[key];
  if (cached != null) return cached;
  _source ??= await rootBundle.load(_asset);
  final bytes = Uint8List.fromList(_source!.buffer.asUint8List());
  _paintLetterDots(bytes, key);
  final family = 'Amiri Names $key';
  await loadFontFromList(bytes, fontFamily: family);
  _loaded[key] = family;
  return family;
}

/// Palette entry 0 is the letter dots. It is stored blue, green, red, alpha.
void _paintLetterDots(Uint8List bytes, int argb) {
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
  final at = cpal + data.getUint32(cpal + 8);
  data.setUint8(at, argb & 0xFF);
  data.setUint8(at + 1, (argb >> 8) & 0xFF);
  data.setUint8(at + 2, (argb >> 16) & 0xFF);
  data.setUint8(at + 3, (argb >> 24) & 0xFF);
}
