import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_icons.dart';
import '../../../l10n/app_strings.dart';
import '../../salah/models/dua.dart';
import '../../salah/screens/dua_card_screen.dart';
import '../../salah/state/app_controller.dart';
import '../data/allah_name_readings.dart';
import '../data/allah_names.dart';
import '../data/dua_citation.dart';
import '../data/dua_entries.dart';
import '../data/dua_myself_store.dart';
import '../data/dua_reading.dart';
import '../data/dua_myself_asides.dart';
import '../data/dua_myself_topics.dart';
import '../models/dua_library_models.dart';
import '../widgets/dua_myself_reading.dart';
import 'dua_guided_screen.dart';

/// Only [topic] is reachable today. The other steps are the dormant optional
/// opening (see [DuaMyselfSessionScreen]).
enum _Step { intro, names, short, salawat, topic }

/// The heart page. Arabic, when asked for, scrolls with the meaning.
Future<void> openDuaForYourselfCard(
  BuildContext context,
  DuaEntry entry,
  String lang, {
  bool replace = false,
  String? titleKey,
}) async {
  final showArabic =
      lang == 'ar' || await DuaMyselfStore.showIndividualArabic();
  final showTransliteration =
      await DuaMyselfStore.showIndividualTransliteration();
  final chosenSeconds = await DuaMyselfStore.individualSeconds();
  if (!context.mounted) return;
  final settings = provider.Provider.of<AppController>(
    context,
    listen: false,
  ).settings;
  final aside = duaMyselfAsideFor(entry.id);
  final route = MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => DuaCardScreen(
      people: const [],
      seconds: chosenSeconds ?? settings.duaCardSeconds,
      vibrationEnabled: settings.duaVibrationEnabled,
      forYourself: _cardText(
        entry,
        lang,
        showArabic: showArabic,
        showTransliteration: showTransliteration,
      ),
      forYourselfTitle: titleKey == null
          ? null
          : t(lang, duaMyselfDisplayTitleKey(titleKey)),
      forYourselfNote: aside?.noteKey == null ? null : t(lang, aside!.noteKey!),
      forYourselfMore: aside?.moreKey == null ? null : t(lang, aside!.moreKey!),
      forYourselfMoreLabel: aside?.moreLabelKey == null
          ? null
          : t(lang, aside!.moreLabelKey!),
      forYourselfSteps: entry.id == 'needs_pain'
          ? duaMyselfPainSteps(lang)
          : const [],
    ),
  );
  final navigator = Navigator.of(context);
  if (replace) {
    navigator.pushReplacement(route);
  } else {
    navigator.push(route);
  }
}

DuaText _cardText(
  DuaEntry entry,
  String lang, {
  required bool showArabic,
  required bool showTransliteration,
}) {
  final shown = entry.textFor(lang);
  final reading = showTransliteration
      ? (duaReadingLine(entry, lang) ?? '')
      : '';
  return DuaText(
    arabic: showArabic ? entry.arabic : '',
    transliteration: reading,
    translation: shown.text.translation,
    source: localizeDuaSource(lang, entry.source),
  );
}

/// Each feeling, then every other topic, in one scroll. No names, no salawat.
///
/// Same motion as a suggested du'a for a loved one: the words glide up and
/// the heart fills. The walk closes once the heart is full.
Future<void> openDuaForYourselfEverything(
  BuildContext context,
  String lang,
) async {
  final showArabic = lang == 'ar' || await DuaMyselfStore.includeArabic();
  final showTransliteration = await DuaMyselfStore.showGuidedTransliteration();
  if (!context.mounted) return;
  final pages = <DuaGuidedPage>[];
  for (final item in duaMyselfEverythingItems()) {
    final entry = duaEntryById(item.$2);
    if (entry == null) continue;
    final aside = duaMyselfAsideFor(entry.id);
    pages.add(
      DuaGuidedPage(
        title: t(lang, duaMyselfDisplayTitleKey(item.$1)),
        dua: _cardText(
          entry,
          lang,
          showArabic: showArabic,
          showTransliteration: showTransliteration,
        ),
        note: aside?.noteKey == null ? null : t(lang, aside!.noteKey!),
        more: aside?.moreKey == null ? null : t(lang, aside!.moreKey!),
        moreLabel: aside?.moreLabelKey == null
            ? null
            : t(lang, aside!.moreLabelKey!),
        steps: entry.id == 'needs_pain' ? duaMyselfPainSteps(lang) : const [],
      ),
    );
  }
  if (pages.isEmpty || !context.mounted) return;
  Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => DuaGuidedScreen(pages: pages),
    ),
  );
}

/// The quiet heart with no suggested words. It fills over the same length
/// as a single du'a, then the full-heart moment plays.
Future<void> openDuaForYourselfOwnWords(BuildContext context) async {
  final chosenSeconds = await DuaMyselfStore.individualSeconds();
  if (!context.mounted) return;
  final settings = provider.Provider.of<AppController>(
    context,
    listen: false,
  ).settings;
  Navigator.of(context).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          DuaOwnWordsScreen(seconds: chosenSeconds ?? settings.duaCardSeconds),
    ),
  );
}

/// Du'a for Myself, topic step: shows the chosen topic (or the feelings
/// choice) and hands off to the heart page ([openDuaForYourselfCard]).
///
/// The flow deliberately has NO mandatory opening: the stack starts at
/// [_Step.topic] and nothing pushes [_Step.intro], [_Step.names],
/// [_Step.short] or [_Step.salawat], so a du'a is reached in one tap. Those
/// steps, their strings, [DuaMyselfStore.reflectOnNames] and
/// [DuaMyselfStore.reflectBeforeDua] are kept, unused, so an optional opening
/// can be added later without rebuilding them. Do not wire them in as a
/// required sequence.
///
/// [topicId] null walks every topic. Nothing here makes the person wait out a
/// timer.
class DuaMyselfSessionScreen extends ConsumerStatefulWidget {
  final String? topicId;

  const DuaMyselfSessionScreen({super.key, this.topicId});

  @override
  ConsumerState<DuaMyselfSessionScreen> createState() =>
      _DuaMyselfSessionScreenState();
}

class _DuaMyselfSessionScreenState
    extends ConsumerState<DuaMyselfSessionScreen> {
  final List<_Step> _stack = [_Step.topic];
  final bool _ready = true;
  bool _namesStyle = true;
  List<AllahName> _window = const [];
  int _topicIndex = 0;

  bool get _everything => widget.topicId == null;

  DuaMyselfTopic get _topic {
    if (_everything) return kDuaMyselfSessionTopics[_topicIndex];
    return duaMyselfTopicById(widget.topicId!) ?? kDuaMyselfTopics.first;
  }

  @override
  void initState() {
    super.initState();
    if (!_everything) {
      final index = kDuaMyselfTopics.indexWhere(
        (topic) => topic.id == widget.topicId,
      );
      if (index >= 0) _topicIndex = index;
    }
  }

  void _go(_Step step) => setState(() => _stack.add(step));

  Future<void> _begin() async {
    final offset = await DuaMyselfStore.namesOffset();
    if (!mounted) return;
    setState(() {
      _window = duaMyselfNameWindow(offset);
      _stack.add(_Step.names);
    });
  }

  Future<void> _namesFinished() async {
    await DuaMyselfStore.advanceNames();
    if (!mounted) return;
    _go(_Step.salawat);
  }

  void _openTopic() {
    final entryId = _topic.entryId;
    final entry = entryId == null ? null : duaEntryById(entryId);
    if (entry == null) {
      if (_stack.last != _Step.topic) _go(_Step.topic);
      return;
    }
    openDuaForYourselfCard(
      context,
      entry,
      ref.read(courseLangProvider),
      replace: true,
    );
  }

  void _stepBack() {
    final step = _stack.last;
    if (step == _Step.topic && _everything && _topicIndex > 0) {
      setState(() => _topicIndex -= 1);
      return;
    }
    if (_stack.length > 1) {
      setState(() => _stack.removeLast());
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _setStyle(bool names) async {
    setState(() => _namesStyle = names);
    await DuaMyselfStore.setReflectOnNames(names);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _stepBack();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: t(lang, 'back'),
            icon: const BackIcon(size: 20),
            onPressed: _stepBack,
          ),
          title: Text(_title(lang)),
        ),
        body: _ready
            ? _body(lang)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  String _title(String lang) {
    switch (_stack.last) {
      case _Step.intro:
        return t(lang, 'duaMyselfOpeningTitle');
      case _Step.names:
        return t(lang, 'duaMyselfNamesOpening');
      case _Step.short:
        return t(lang, 'duaMyselfShortOpening');
      case _Step.salawat:
        return t(lang, 'duaMyselfSalawatTitle');
      case _Step.topic:
        return t(lang, _topic.titleKey);
    }
  }

  Widget _body(String lang) {
    switch (_stack.last) {
      case _Step.intro:
        return _intro(lang);
      case _Step.names:
        return _NamesStep(
          lang: lang,
          names: _window,
          onFinished: _namesFinished,
          onSkip: () => _go(_Step.salawat),
        );
      case _Step.short:
        return _scrollStep(
          lang: lang,
          child: _entryReading(lang, 'myself_short_opening'),
          primary: t(lang, 'duaMyselfContinue'),
          onPrimary: () => _go(_Step.salawat),
          secondary: t(lang, 'duaMyselfSkipToDua'),
          onSecondary: _openTopic,
        );
      case _Step.salawat:
        return _scrollStep(
          lang: lang,
          child: _entryReading(lang, 'dhikr_salawat_ibrahim'),
          primary: t(lang, 'duaMyselfContinue'),
          onPrimary: _openTopic,
          secondary: t(lang, 'duaMyselfSkip'),
          onSecondary: _openTopic,
        );
      case _Step.topic:
        return _topicStep(lang);
    }
  }

  Widget _intro(String lang) {
    return _scrollStep(
      lang: lang,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            t(lang, 'duaMyselfOpeningBody'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              height: 1.45,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          RadioGroup<bool>(
            groupValue: _namesStyle,
            onChanged: (value) {
              if (value != null) _setStyle(value);
            },
            child: Column(
              children: [
                _styleTile(
                  lang: lang,
                  names: true,
                  title: t(lang, 'duaMyselfNamesOpening'),
                  hint: t(lang, 'duaMyselfNamesOpeningHint'),
                ),
              ],
            ),
          ),
        ],
      ),
      primary: t(lang, 'duaMyselfBegin'),
      onPrimary: _begin,
      extra: TextButton(
        key: const ValueKey('dua-myself-skip-to-dua'),
        onPressed: _openTopic,
        child: Text(t(lang, 'duaMyselfSkipToDua')),
      ),
    );
  }

  Widget _styleTile({
    required String lang,
    required bool names,
    required String title,
    required String hint,
  }) {
    final selected = _namesStyle == names;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? AppColors.gold.withValues(alpha: 0.16)
            : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? AppColors.gold : AppColors.border),
        ),
        child: RadioListTile<bool>(
          value: names,
          activeColor: AppColors.gold,
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          subtitle: Text(
            hint,
            style: TextStyle(color: AppColors.textSecondary, height: 1.35),
          ),
        ),
      ),
    );
  }

  Widget _topicStep(String lang) {
    final topic = _topic;
    if (!topic.isFeeling) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            t(lang, 'duaMyselfNeedsReview'),
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      children: [
        for (final feeling in kDuaMyselfFeelings) ...[
          _FeelingChoice(
            title: t(lang, feeling.$1),
            onTap: () {
              final entry = duaEntryById(feeling.$2);
              if (entry == null) return;
              openDuaForYourselfCard(
                context,
                entry,
                lang,
                titleKey: feeling.$1,
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _entryReading(String lang, String id) {
    final entry = duaEntryById(id);
    if (entry == null) {
      return Text(
        t(lang, 'duaMyselfNeedsReview'),
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textSecondary),
      );
    }
    return DuaMyselfReading(entry: entry, lang: lang);
  }

  Widget _scrollStep({
    required String lang,
    required Widget child,
    required String primary,
    required VoidCallback onPrimary,
    String? secondary,
    VoidCallback? onSecondary,
    Widget? extra,
  }) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [child],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                key: ValueKey('dua-myself-primary-$primary'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.onGold,
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: onPrimary,
                child: Text(
                  primary,
                  style: TextStyle(
                    color: AppColors.onGold,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
              if (secondary != null && onSecondary != null)
                TextButton(onPressed: onSecondary, child: Text(secondary)),
              if (extra != null) extra,
            ],
          ),
        ),
      ],
    );
  }
}

class _FeelingChoice extends StatelessWidget {
  const _FeelingChoice({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.gold),
            ],
          ),
        ),
      ),
    );
  }
}

/// One name at a time. It moves on after 3 seconds, and the person can
/// pause, go back, move on, or leave the names for the salawat.
class _NamesStep extends ConsumerStatefulWidget {
  final String lang;
  final List<AllahName> names;
  final VoidCallback onFinished;
  final VoidCallback onSkip;

  const _NamesStep({
    required this.lang,
    required this.names,
    required this.onFinished,
    required this.onSkip,
  });

  @override
  ConsumerState<_NamesStep> createState() => _NamesStepState();
}

class _NamesStepState extends ConsumerState<_NamesStep>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tick = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  );
  int _index = 0;
  int _gen = 0;
  bool _paused = false;
  bool _still = false;
  bool _left = false;

  @override
  void initState() {
    super.initState();
    _tick.addStatusListener((status) {
      if (status != AnimationStatus.completed || !mounted) return;
      final gen = _gen;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _left || gen != _gen) return;
        _forward(fromTimer: true);
      });
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _tick.stop();
    } else if (!_paused && !_tick.isAnimating && _tick.value < 1) {
      _tick.forward();
    }
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  void _finish() {
    if (_left) return;
    _left = true;
    _tick.stop();
    widget.onFinished();
  }

  void _forward({required bool fromTimer}) {
    if (_left) return;
    _gen += 1;
    if (_index >= widget.names.length - 1) {
      if (fromTimer) _finish();
      return;
    }
    setState(() => _index += 1);
    _tick.value = 0;
    if (!_paused && !_still) _tick.forward();
  }

  void _back() {
    if (_index == 0) return;
    _gen += 1;
    setState(() => _index -= 1);
    _tick.value = 0;
    if (!_paused && !_still) _tick.forward();
  }

  void _togglePause() {
    setState(() => _paused = !_paused);
    if (_paused || _still) {
      _tick.stop();
    } else {
      _tick.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    if (widget.names.isEmpty) {
      return Center(child: Text(t(lang, 'duaMyselfNeedsReview')));
    }
    final name = widget.names[_index];
    final meaning = allahNameMeaning(lang, name);
    final local = allahNamesUseLocalMeaning(lang);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
            children: [
              Text(
                tv(lang, 'duaMyselfCount', {
                  'n': _index + 1,
                  'total': widget.names.length,
                }),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textReadable,
                ),
              ),
              const SizedBox(height: 28),
              Semantics(
                excludeSemantics: true,
                label:
                    '${allahNameLabel(lang, name)}. $meaning. ${tv(lang, 'duaMyselfCount', {'n': _index + 1, 'total': widget.names.length})}',
                child: Column(
                  children: [
                    Text(
                      name.arabic,
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(
                        fontSize: 40,
                        height: 1.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      allahNameReading(lang, name),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      meaning,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.4,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!local) ...[
                const SizedBox(height: 12),
                Text(
                  t(lang, 'duaTranslationPending'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: AppColors.textReadable),
                ),
              ],
              const SizedBox(height: 28),
              Text(
                t(lang, 'duaMyselfNamesNote'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              TextButton(
                key: const ValueKey('dua-myself-name-back'),
                onPressed: _index == 0 ? null : _back,
                child: Text(t(lang, 'back')),
              ),
              TextButton(
                key: const ValueKey('dua-myself-pause'),
                onPressed: _still ? null : _togglePause,
                child: Text(
                  t(lang, _paused ? 'duaMyselfResume' : 'duaMyselfPause'),
                ),
              ),
              TextButton(
                key: const ValueKey('dua-myself-name-next'),
                onPressed: () {
                  if (_index >= widget.names.length - 1) {
                    _finish();
                  } else {
                    _forward(fromTimer: false);
                  }
                },
                child: Text(t(lang, 'duaMyselfNext')),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: TextButton(
            onPressed: widget.onSkip,
            child: Text(t(lang, 'duaMyselfSkip')),
          ),
        ),
      ],
    );
  }
}
