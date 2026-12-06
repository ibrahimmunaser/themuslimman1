import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_icons.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_langs.dart';
import '../data/dua_entries.dart';
import '../data/dua_myself_store.dart';
import '../data/dua_myself_topics.dart';
import '../widgets/dua_myself_reading.dart';

/// Make Dua for Everything on one page.
///
/// The 99 names are one sentence, then the salawat, then each du'a.
/// The page glides downward on its own, the way the loved-ones card does.
/// A finger can take over. There is no Next button.
class DuaMyselfEverythingScreen extends ConsumerStatefulWidget {
  const DuaMyselfEverythingScreen({super.key});

  @override
  ConsumerState<DuaMyselfEverythingScreen> createState() =>
      _DuaMyselfEverythingScreenState();
}

class _DuaMyselfEverythingScreenState
    extends ConsumerState<DuaMyselfEverythingScreen>
    with SingleTickerProviderStateMixin {
  final _scroller = ScrollController();
  late final Ticker _ticker = createTicker(_onTick);
  Duration? _lastTick;
  bool _holding = false;
  bool _still = false;
  bool _arabic = false;
  bool _reading = false;

  /// How fast the page glides, in logical pixels per second.
  static const _speed = 24.0;

  @override
  void initState() {
    super.initState();
    _loadToggles();
    WidgetsBinding.instance.addPostFrameCallback((_) => _arm());
  }

  Future<void> _loadToggles() async {
    final arabic = await DuaMyselfStore.includeArabic();
    final reading = await DuaMyselfStore.includeReading();
    if (!mounted) return;
    setState(() {
      _arabic = arabic;
      _reading = reading;
    });
  }

  /// Stay on the first line briefly, the way the loved-ones card does,
  /// then start the glide.
  Future<void> _arm() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    _startGlide();
  }

  void _startGlide() {
    if (!mounted || _holding || _still || _ticker.isActive) return;
    if (!_scroller.hasClients) return;
    if (_scroller.offset >= _scroller.position.maxScrollExtent - 1) return;
    _lastTick = null;
    _ticker.start();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _scroller.dispose();
    super.dispose();
  }

  /// Moves a fixed distance each moment. A big gap between frames is
  /// skipped, so a stall does not throw the page forward.
  void _onTick(Duration elapsed) {
    if (!_scroller.hasClients || _holding || _still) return;
    final previous = _lastTick;
    _lastTick = elapsed;
    if (previous == null) return;
    final dt = (elapsed - previous).inMicroseconds / 1000000.0;
    if (dt <= 0 || dt > 0.05) return;
    final position = _scroller.position;
    final next = (position.pixels + _speed * dt)
        .clamp(0.0, position.maxScrollExtent)
        .toDouble();
    if (next <= position.pixels) {
      _ticker.stop();
      return;
    }
    // correctPixels does not restart the scroll physics. jumpTo does,
    // and that restart was the hitch.
    position.correctPixels(next);
    position.notifyListeners();
  }

  bool _onScroll(ScrollNotification note) {
    if (note is ScrollStartNotification && note.dragDetails != null) {
      _holding = true;
      _ticker.stop();
      _lastTick = null;
    } else if (note is ScrollEndNotification && _holding) {
      _holding = false;
      // Wait one frame. A flick keeps moving on its own, and this
      // glide should start only after that movement has settled.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _holding || _still || !_scroller.hasClients) return;
        if (_scroller.position.isScrollingNotifier.value) return;
        _startGlide();
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final align = isRtlCourseLang(lang) ? TextAlign.right : TextAlign.left;
    final youAre = TextStyle(
      fontSize: 22,
      height: 1.65,
      color: AppColors.textSecondary,
    );
    final nameStyle = TextStyle(
      fontSize: 22,
      height: 1.65,
      fontWeight: FontWeight.w700,
      color: AppColors.gold,
    );
    final salawat = duaEntryById('dhikr_salawat_ibrahim');
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: t(lang, 'back'),
          icon: const BackIcon(size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(t(lang, 'duaMyselfEverything')),
      ),
      body: Column(
        children: [
          if (lang != 'ar') _toggles(lang),
          Expanded(
            child: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: SingleChildScrollView(
          controller: _scroller,
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text.rich(
              TextSpan(
                children: [
                  for (final piece in duaMyselfNamePieces(
                    lang,
                    includeArabicNames: _arabic,
                  )) ...[
                    TextSpan(text: piece.$1, style: youAre),
                    TextSpan(text: piece.$2, style: nameStyle),
                    if (piece.$3.isNotEmpty)
                      TextSpan(text: piece.$3, style: youAre),
                  ],
                  TextSpan(text: '.', style: youAre),
                ],
              ),
              textAlign: align,
            ),
            const SizedBox(height: 16),
            Text(
              t(lang, 'duaMyselfNamesNote'),
              textAlign: align,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 36),
            if (salawat != null)
              DuaMyselfReading(
                entry: salawat,
                lang: lang,
                translationOnly: true,
                includeArabic: _arabic,
                includeTransliteration: _reading,
              ),
            for (final topic in kDuaMyselfSessionTopics) ...[
              const SizedBox(height: 36),
              if (duaEntryById(topic.entryId!) case final entry?)
                DuaMyselfReading(
                  entry: entry,
                  lang: lang,
                  heading: t(lang, topic.titleKey),
                  translationOnly: true,
                  includeArabic: _arabic,
                  includeTransliteration: _reading,
                ),
            ],
          ],
          ),
        ),
          ),
          ),
        ],
      ),
    );
  }

  Widget _toggles(String lang) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        children: [
          _toggle(
            t(lang, 'duaMyselfShowArabic'),
            _arabic,
            (value) {
              setState(() => _arabic = value);
              DuaMyselfStore.setIncludeArabic(value);
            },
          ),
          _toggle(
            t(lang, 'duaMyselfShowReading'),
            _reading,
            (value) {
              setState(() => _reading = value);
              DuaMyselfStore.setIncludeReading(value);
            },
          ),
        ],
      ),
    );
  }

  Widget _toggle(String label, bool value, ValueChanged<bool> onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
          Switch(
            value: value,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            activeThumbColor: AppColors.gold,
            activeTrackColor: AppColors.gold.withValues(alpha: 0.45),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
