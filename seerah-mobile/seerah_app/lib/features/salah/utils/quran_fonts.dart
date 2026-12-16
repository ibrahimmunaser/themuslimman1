import 'dart:typed_data';
import 'dart:ui' show loadFontFromList;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/course_numbers.dart';
import '../models/prayer_settings.dart';
import '../state/app_controller.dart';
import '../utils/quran_l10n.dart';

/// Applies the user's chosen [QuranFontOption] to [base], keeping every
/// other property (color, size, weight, height, letter spacing, ...) from
/// [base] unchanged. Use this for all Quran verse / Bismillah text so the
/// font picker (see [showQuranFontPicker]) actually takes effect.
TextStyle quranTextStyle(QuranFontOption font, TextStyle base) {
  switch (font) {
    case QuranFontOption.amiriQuran:
      // The letters follow [base.color]. The vowel marks are a separate
      // color baked into the font, so they use a copy painted to that same
      // color. See [ensureAmiriVowelColor].
      return base.copyWith(fontFamily: amiriQuranFamily(base.color));
    case QuranFontOption.scheherazadeNew:
      return GoogleFonts.scheherazadeNew(textStyle: base);
    case QuranFontOption.lateef:
      return GoogleFonts.lateef(textStyle: base);
  }
}

const _amiriBundledFamily = 'Amiri Quran Gold';
const _amiriAsset = 'assets/fonts/AmiriQuranGold.ttf';

/// White vowel marks are already in the bundled face, matching the
/// default theme's white letters. The family is still rebuilt for white,
/// because the recitation marks need a brighter blue on a dark page.
const _bundledVowelColor = 0xFFFFFFFF;

/// Palette entry 3 in the bundled face: a navy blue that disappears
/// against a black page. Light letters get a brighter blue; dark letters
/// (a light page) keep the navy, which stays readable there.
const _brightRecitationBlue = 0xFF6EBEFF;
const _deepRecitationBlue = 0xFF336699;

final _amiriFamilies = <int, String>{};
ByteData? _amiriSource;

/// Family whose vowel marks match [color]. Falls back to the bundled face
/// until [ensureAmiriVowelColor] has finished for that color.
String amiriQuranFamily(Color? color) {
  final key = (color ?? const Color(_bundledVowelColor)).toARGB32();
  return _amiriFamilies[key] ?? _amiriBundledFamily;
}

/// Loads an Amiri Quran face whose vowel marks are [color], the same color
/// as the letters, and whose blue recitation marks are bright enough for
/// that page.
Future<void> ensureAmiriVowelColor(Color color) async {
  final key = color.toARGB32();
  if (_amiriFamilies.containsKey(key)) return;
  _amiriSource ??= await rootBundle.load(_amiriAsset);
  final bytes = Uint8List.fromList(_amiriSource!.buffer.asUint8List());
  _paintVowelMarks(bytes, key);
  final family = 'Amiri Quran $key';
  await loadFontFromList(bytes, fontFamily: family);
  _amiriFamilies[key] = family;
}

/// Palette entry 0 is the vowel marks. Entry 3 is the blue recitation
/// marks. Both are stored blue, green, red, alpha.
void _paintVowelMarks(Uint8List bytes, int letterArgb) {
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
  _writePalette(data, records, letterArgb);
  final r = (letterArgb >> 16) & 0xFF;
  final g = (letterArgb >> 8) & 0xFF;
  final b = letterArgb & 0xFF;
  final lightLetters = 0.2126 * r + 0.7152 * g + 0.0722 * b >= 140;
  _writePalette(
    data,
    records + 12,
    lightLetters ? _brightRecitationBlue : _deepRecitationBlue,
  );
}

void _writePalette(ByteData data, int at, int argb) {
  data.setUint8(at, argb & 0xFF);
  data.setUint8(at + 1, (argb >> 8) & 0xFF);
  data.setUint8(at + 2, (argb >> 16) & 0xFF);
  data.setUint8(at + 3, (argb >> 24) & 0xFF);
}

/// How much bigger or smaller than the designed size the Quran Arabic and
/// its translation should be. 1 leaves the reader as it was drawn.
class QuranReadingMetrics {
  final double arabicScale;
  final double translationScale;

  const QuranReadingMetrics({this.arabicScale = 1, this.translationScale = 1});

  double arabic(double base) => base * arabicScale;

  double translation(double base) => base * translationScale;

  @override
  bool operator ==(Object other) =>
      other is QuranReadingMetrics &&
      other.arabicScale == arabicScale &&
      other.translationScale == translationScale;

  @override
  int get hashCode => Object.hash(arabicScale, translationScale);
}

/// The saved text sizes, subscribed for rebuilds. Safe before the app's
/// [AppController] provider exists: both sizes stay at 1 until it loads.
QuranReadingMetrics watchQuranReadingMetrics(BuildContext context) {
  return context.select<AppController?, QuranReadingMetrics>(
    (c) => QuranReadingMetrics(
      arabicScale: c?.settings.quranArabicScale ?? 1,
      translationScale: c?.settings.quranTranslationScale ?? 1,
    ),
  );
}

/// The user's chosen Quran font, subscribed for rebuilds — but safe to call
/// before the app's [AppController] provider exists.
///
/// main.dart only mounts that provider once SalahBootstrap finishes loading
/// (asynchronously, and slowly on low-end phones), while the Quran reader
/// screens are reachable from the very first frame. A plain
/// `context.select<AppController, …>` there threw ProviderNotFoundException
/// (Sentry SEERAH-MOBILE-8/3). The nullable lookup returns null instead, and
/// we fall back to the default font until the provider appears — at which
/// point this rebuilds with the real preference.
QuranFontOption watchQuranFont(BuildContext context) {
  return context.select<AppController?, QuranFontOption?>(
        (c) => c?.settings.quranFont,
      ) ??
      const PrayerSettings().quranFont;
}

/// The basmala, shown in the size preview. It is the same opening the
/// readers already display; it is not a generated verse.
const quranPreviewArabic =
    '\u0628\u0650\u0633\u0652\u0645\u0650 \u0671\u0644\u0644\u0651\u064e\u0647\u0650 '
    '\u0671\u0644\u0631\u0651\u064e\u062d\u0652\u0645\u064e\u0670\u0646\u0650 '
    '\u0671\u0644\u0631\u0651\u064e\u062d\u0650\u064a\u0645\u0650';

/// Bottom sheet for the Quran font and the two text sizes. The sample
/// redraws as either size moves. Opened from the Quran screens and from
/// Settings.
Future<void> showQuranFontPicker(BuildContext context) async {
  final controller = context.read<AppController?>();
  // Preferences aren't loaded yet; nothing to change.
  if (controller == null) return;
  final settings = controller.settings;
  // One save at a time, so a quick second tap cannot write an older size
  // back over a newer one.
  var pending = Future<void>.value();

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      return QuranTextSettings(
        font: settings.quranFont,
        arabicScale: settings.quranArabicScale,
        translationScale: settings.quranTranslationScale,
        onChanged: (font, arabic, translation) {
          pending = pending.then((_) {
            return controller.saveAppearance(
              controller.settings.copyWith(
                quranFont: font,
                quranArabicScale: arabic,
                quranTranslationScale: translation,
              ),
            );
          });
        },
      );
    },
  );
  await pending;
}

/// Font choice plus independent Arabic and translation sizes, with a
/// sample that follows the sliders.
class QuranTextSettings extends StatefulWidget {
  final QuranFontOption font;
  final double arabicScale;
  final double translationScale;
  final void Function(QuranFontOption font, double arabic, double translation)
  onChanged;

  const QuranTextSettings({
    super.key,
    required this.font,
    required this.arabicScale,
    required this.translationScale,
    required this.onChanged,
  });

  @override
  State<QuranTextSettings> createState() => _QuranTextSettingsState();
}

class _QuranTextSettingsState extends State<QuranTextSettings> {
  late QuranFontOption _font = widget.font;
  late double _arabic = clampQuranTextScale(widget.arabicScale);
  late double _translation = clampQuranTextScale(widget.translationScale);

  void _publish() {
    widget.onChanged(_font, _arabic, _translation);
  }

  void _nudge({required bool arabic, required double delta}) {
    final current = arabic ? _arabic : _translation;
    final next = clampQuranTextScale(current + delta);
    if (next == current) return;
    setState(() {
      if (arabic) {
        _arabic = next;
      } else {
        _translation = next;
      }
    });
    _publish();
  }

  @override
  Widget build(BuildContext context) {
    final lang = quranLang(context);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: ListView(
          key: const ValueKey('quran-text-settings'),
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                Expanded(
                  child: Text(
                    qc(context, 'textSizeTitle'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
            const SizedBox(height: 12),
            _Preview(
              font: _font,
              arabicScale: _arabic,
              translationScale: _translation,
            ),
            const SizedBox(height: 8),
            _SizeRow(
              label: qc(context, 'arabicSize'),
              scale: _arabic,
              lang: lang,
              sliderKey: const ValueKey('quran-arabic-slider'),
              smallerKey: const ValueKey('quran-arabic-smaller'),
              largerKey: const ValueKey('quran-arabic-larger'),
              onNudge: (delta) => _nudge(arabic: true, delta: delta),
              onSlide: (value) =>
                  setState(() => _arabic = clampQuranTextScale(value)),
              onSlideEnd: _publish,
            ),
            _SizeRow(
              label: qc(context, 'translationSize'),
              scale: _translation,
              lang: lang,
              sliderKey: const ValueKey('quran-translation-slider'),
              smallerKey: const ValueKey('quran-translation-smaller'),
              largerKey: const ValueKey('quran-translation-larger'),
              onNudge: (delta) => _nudge(arabic: false, delta: delta),
              onSlide: (value) =>
                  setState(() => _translation = clampQuranTextScale(value)),
              onSlideEnd: _publish,
            ),
            const Divider(height: 28),
            Text(
              qc(context, 'fontTitle'),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            RadioGroup<QuranFontOption>(
              groupValue: _font,
              onChanged: (value) {
                if (value == null || value == _font) return;
                setState(() => _font = value);
                _publish();
              },
              child: Column(
                children: [
                  for (final font in QuranFontOption.values)
                    RadioListTile<QuranFontOption>(
                      value: font,
                      contentPadding: EdgeInsets.zero,
                      title: Text(font.displayName),
                      subtitle: Text(qc(context, font.descriptionKey)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  final QuranFontOption font;
  final double arabicScale;
  final double translationScale;

  const _Preview({
    required this.font,
    required this.arabicScale,
    required this.translationScale,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      child: Padding(
        // Extra room above the line so vowel marks are not cut off when
        // Arabic is at its largest size.
        padding: const EdgeInsets.fromLTRB(14, 20, 14, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              quranPreviewArabic,
              key: const ValueKey('quran-text-preview-arabic'),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: quranTextStyle(
                font,
                TextStyle(
                  fontSize: 24 * arabicScale,
                  height: 2.1,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              qc(context, 'textSizePreview'),
              key: const ValueKey('quran-text-preview-translation'),
              textDirection: quranTranslationDirection(quranLang(context)),
              textAlign: TextAlign.start,
              style: TextStyle(
                fontSize: 15 * translationScale,
                height: 1.5,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SizeRow extends StatelessWidget {
  final String label;
  final double scale;
  final String lang;
  final Key sliderKey;
  final Key smallerKey;
  final Key largerKey;
  final ValueChanged<double> onNudge;
  final ValueChanged<double> onSlide;
  final VoidCallback onSlideEnd;

  const _SizeRow({
    required this.label,
    required this.scale,
    required this.lang,
    required this.sliderKey,
    required this.smallerKey,
    required this.largerKey,
    required this.onNudge,
    required this.onSlide,
    required this.onSlideEnd,
  });

  @override
  Widget build(BuildContext context) {
    final percent = lang == 'zh'
        ? '${(scale * 100).round()}%'
        : '${localizeNumerals(lang, '${(scale * 100).round()}')}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(percent),
            IconButton(
              key: smallerKey,
              tooltip: label,
              visualDensity: VisualDensity.compact,
              onPressed: scale <= quranTextScaleMin
                  ? null
                  : () => onNudge(-0.1),
              icon: const Icon(Icons.text_decrease_rounded),
            ),
            IconButton(
              key: largerKey,
              tooltip: label,
              visualDensity: VisualDensity.compact,
              onPressed: scale >= quranTextScaleMax ? null : () => onNudge(0.1),
              icon: const Icon(Icons.text_increase_rounded),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.gold,
            inactiveTrackColor: AppColors.gold.withValues(alpha: 0.38),
            thumbColor: AppColors.gold,
            overlayColor: AppColors.gold.withValues(alpha: 0.15),
            trackHeight: 4,
            tickMarkShape: SliderTickMarkShape.noTickMark,
            padding: const EdgeInsets.only(top: 0, bottom: 4),
          ),
          child: Slider(
            key: sliderKey,
            value: scale,
            min: quranTextScaleMin,
            max: quranTextScaleMax,
            divisions: 8,
            label: percent,
            onChanged: onSlide,
            onChangeEnd: (_) => onSlideEnd(),
          ),
        ),
      ],
    );
  }
}
