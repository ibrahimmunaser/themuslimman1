import 'package:flutter/material.dart';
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
      // Not GoogleFonts.amiriQuran(): upstream ships the COLR/CPAL-colored
      // AmiriQuranColored.ttf, which bakes its diacritic/ayah-marker colors
      // directly into the font's palette table, ignoring TextStyle.color.
      // "Amiri Quran Gold" is a locally bundled copy with that palette
      // patched to this app's gold instead of the original red/green — see
      // assets/fonts/AmiriQuranGold.ttf and the pubspec `fonts:` entry.
      return base.copyWith(fontFamily: 'Amiri Quran Gold');
    case QuranFontOption.scheherazadeNew:
      return GoogleFonts.scheherazadeNew(textStyle: base);
    case QuranFontOption.lateef:
      return GoogleFonts.lateef(textStyle: base);
    case QuranFontOption.notoNaskhArabic:
      return GoogleFonts.notoNaskhArabic(textStyle: base);
  }
}

/// How much bigger or smaller than the designed size the Quran Arabic and
/// its translation should be. 1 leaves the reader as it was drawn.
class QuranReadingMetrics {
  final double arabicScale;
  final double translationScale;

  const QuranReadingMetrics({
    this.arabicScale = 1,
    this.translationScale = 1,
  });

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
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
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
              onSlide: (value) => setState(
                () => _arabic = clampQuranTextScale(value),
              ),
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
              onSlide: (value) => setState(
                () => _translation = clampQuranTextScale(value),
              ),
              onSlideEnd: _publish,
            ),
            const Divider(height: 28),
            Text(
              qc(context, 'fontTitle'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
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
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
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
                  height: 1.8,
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
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
            Text(percent),
            IconButton(
              key: smallerKey,
              tooltip: label,
              onPressed: scale <= quranTextScaleMin
                  ? null
                  : () => onNudge(-0.1),
              icon: const Icon(Icons.text_decrease_rounded),
            ),
            IconButton(
              key: largerKey,
              tooltip: label,
              onPressed: scale >= quranTextScaleMax
                  ? null
                  : () => onNudge(0.1),
              icon: const Icon(Icons.text_increase_rounded),
            ),
          ],
        ),
        Slider(
          key: sliderKey,
          value: scale,
          min: quranTextScaleMin,
          max: quranTextScaleMax,
          divisions: 8,
          label: percent,
          onChanged: onSlide,
          onChangeEnd: (_) => onSlideEnd(),
        ),
      ],
    );
  }
}
