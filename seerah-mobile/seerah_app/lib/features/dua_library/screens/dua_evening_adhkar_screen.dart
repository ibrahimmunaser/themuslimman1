import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../salah/utils/quran_fonts.dart' show ensureAmiriVowelColor;
import '../data/adhkar_prefs.dart';
import '../data/evening_adhkar.dart';
import '../data/morning_adhkar.dart';
import '../services/adhkar_audio_controller.dart';
import 'adhkar_widgets.dart';
import 'dua_morning_adhkar_settings_screen.dart';

/// Evening adhkar: the 18 du'as and dhikr, each with its Arabic text, how
/// many times it is read, and the Arabic recording, which plays that many
/// times.
///
/// The recordings are Arabic only in every app language; the headings and
/// labels follow the app language. Several items are shared, word-for-word,
/// with the Morning adhkar (e.g. Ayat al-Kursi, the three Quls, Sayyid
/// al-Istighfar), so they reuse the same titleKey, translations, and audio.
class DuaEveningAdhkarScreen extends ConsumerStatefulWidget {
  /// Replaces the real audio engine in tests.
  final AdhkarClipPlayer? player;

  /// Pause between repeats. Tests pass [Duration.zero].
  final Duration gap;

  const DuaEveningAdhkarScreen({
    super.key,
    this.player,
    this.gap = const Duration(milliseconds: 700),
  });

  @override
  ConsumerState<DuaEveningAdhkarScreen> createState() =>
      _DuaEveningAdhkarScreenState();
}

class _DuaEveningAdhkarScreenState
    extends ConsumerState<DuaEveningAdhkarScreen> {
  late final AdhkarAudioController _audio = AdhkarAudioController(
    player: widget.player,
    gap: widget.gap,
  );

  /// Every part across every item, in the order they appear on the page --
  /// what "Listen" advances through once each part finishes on its own.
  late final List<AdhkarPart> _flatParts = [
    for (final item in kEveningAdhkar) ...item.parts,
  ];

  /// One scroll-anchor per part, so finishing a part can bring the next one
  /// into view automatically.
  late final Map<String, GlobalKey> _partKeys = {
    for (final part in _flatParts) part.id: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _audio.addListener(_onAudio);
    // Amiri keeps its vowel marks in their own color. Match them to the
    // color the Quran passages draw their letters in (the same as the
    // Quran section), or they stay white and vanish on a light theme.
    ensureAmiriVowelColor(AppColors.textPrimary).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _onAudio() {
    if (!mounted || !_audio.takeFailure()) return;
    final lang = ref.read(courseLangProvider);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(t(lang, 'adhkarAudioError'))));
  }

  @override
  void dispose() {
    _audio.removeListener(_onAudio);
    _audio.dispose();
    super.dispose();
  }

  /// Plays [start], then -- as long as each part finishes on its own rather
  /// than being stopped or replaced -- moves on to the next part on the
  /// page, scrolling it into view, until the last one finishes.
  Future<void> _playFrom(AdhkarPart start) async {
    final prefs = ref.read(adhkarPrefsProvider);
    final lang = ref.read(courseLangProvider);
    // The spoken translation is in the app language; Arabic has none.
    final translationLang = prefs.playTranslation && lang != 'ar' ? lang : null;
    if (!prefs.playArabic && translationLang == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(t(lang, 'adhkarNoAudioChosen'))));
      return;
    }
    var current = start;
    _scrollToPart(current);
    while (mounted) {
      final finishedOnItsOwn = await _audio.play(
        current,
        arabic: prefs.playArabic,
        translationLang: translationLang,
      );
      if (!mounted || !finishedOnItsOwn) return;
      final i = _flatParts.indexOf(current);
      if (i < 0 || i == _flatParts.length - 1) return;
      current = _flatParts[i + 1];
      _scrollToPart(current);
    }
  }

  void _scrollToPart(AdhkarPart part) {
    final renderContext = _partKeys[part.id]?.currentContext;
    if (renderContext == null) return;
    Scrollable.ensureVisible(
      renderContext,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(t(lang, 'eveningAdhkar')),
        actions: [
          IconButton(
            key: const ValueKey('adhkar-settings'),
            tooltip: t(lang, 'eveningAdhkarSettings'),
            icon: const Icon(Icons.tune_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const DuaMorningAdhkarSettingsScreen(
                  titleKey: 'eveningAdhkarSettings',
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _audio,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
              child: Text(
                t(lang, 'adhkarIntro'),
                style: TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: AppColors.textReadable,
                ),
              ),
            ),
            for (var i = 0; i < kEveningAdhkar.length; i++)
              AdhkarItemCard(
                key: ValueKey('adhkar-item-${kEveningAdhkar[i].id}'),
                number: i + 1,
                item: kEveningAdhkar[i],
                lang: lang,
                audio: _audio,
                partKeys: _partKeys,
                onPlay: _playFrom,
              ),
          ],
        ),
      ),
    );
  }
}
