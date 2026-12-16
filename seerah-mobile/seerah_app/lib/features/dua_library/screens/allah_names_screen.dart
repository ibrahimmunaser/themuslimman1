import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/app_theme_provider.dart';
import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_numbers.dart';
import '../../../l10n/quran_strings.dart';
import '../../../l10n/salah_phrases.dart';
import '../../salah/screens/surah_reader_screen.dart';
import '../data/allah_name_font.dart';
import '../data/allah_name_readings.dart';
import '../data/allah_names.dart';
import '../data/dua_entries.dart';
import '../models/dua_library_models.dart';
import 'dua_entry_detail_screen.dart';

String _nameNumber(String lang, int n) =>
    lang == 'zh' ? '$n' : formatCourseNumber(lang, n);

/// The calligraphic face bundled with the app, used until the theme-colored
/// copy of it has loaded.
const _nameFont = 'Amiri Quran Gold';

String _nameFontFor(WidgetRef ref) =>
    ref.watch(allahNameFontProvider).valueOrNull ?? _nameFont;

/// An eight-point star: two squares, one turned an eighth of a turn.
Path _starPath(Offset center, double radius, double turn) {
  final path = Path();
  for (var square = 0; square < 2; square++) {
    final start = turn + square * math.pi / 4;
    for (var corner = 0; corner < 4; corner++) {
      final angle = start + corner * math.pi / 2;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      corner == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }
    path.close();
  }
  return path;
}

/// The moving ornament behind a name: a breathing glow, two stars turning
/// against each other, a ring of beads, and a few sparkles.
class _OrnamentPainter extends CustomPainter {
  final double t;
  final Color color;
  final Color light;

  const _OrnamentPainter({
    required this.t,
    required this.color,
    required this.light,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final breath = (math.sin(t * math.pi * 2 * 3) + 1) / 2;

    canvas.drawCircle(
      center,
      r * (0.80 + breath * 0.08),
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                color.withValues(alpha: 0.30 + breath * 0.12),
                color.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(
                center: center,
                radius: r * (0.80 + breath * 0.08),
              ),
            ),
    );

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = math.max(1.2, r * 0.016);

    canvas.drawPath(
      _starPath(center, r * 0.92, t * math.pi * 2),
      line..color = color.withValues(alpha: 0.55),
    );
    canvas.drawPath(
      _starPath(center, r * 0.74, -t * math.pi * 2 * 2),
      line..color = light.withValues(alpha: 0.38),
    );
    canvas.drawCircle(
      center,
      r * 0.60,
      line..color = color.withValues(alpha: 0.30),
    );

    // Beads travelling round the ring.
    const beads = 16;
    for (var i = 0; i < beads; i++) {
      final angle = (i / beads + t) * math.pi * 2;
      final lit = (math.sin((i / beads - t * 4) * math.pi * 2) + 1) / 2;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * r * 0.60,
        r * (0.012 + lit * 0.014),
        Paint()..color = light.withValues(alpha: 0.35 + lit * 0.6),
      );
    }

    // Sparkles that fade in and out at their own pace.
    const sparkles = [
      (-0.82, -0.62, 0.00),
      (0.86, -0.50, 0.30),
      (-0.90, 0.52, 0.55),
      (0.78, 0.70, 0.80),
      (0.05, -0.97, 0.42),
      (-0.10, 0.96, 0.15),
    ];
    for (final (dx, dy, phase) in sparkles) {
      final glow = math
          .pow((math.sin((t * 5 + phase) * math.pi * 2) + 1) / 2, 2)
          .toDouble();
      final at = center + Offset(dx, dy) * r;
      final arm = r * (0.03 + glow * 0.05);
      final sparkle = Path()
        ..moveTo(at.dx, at.dy - arm)
        ..quadraticBezierTo(at.dx, at.dy, at.dx + arm, at.dy)
        ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy + arm)
        ..quadraticBezierTo(at.dx, at.dy, at.dx - arm, at.dy)
        ..quadraticBezierTo(at.dx, at.dy, at.dx, at.dy - arm);
      canvas.drawPath(
        sparkle,
        Paint()..color = light.withValues(alpha: 0.25 + glow * 0.75),
      );
    }
  }

  @override
  bool shouldRepaint(_OrnamentPainter old) =>
      old.t != t || old.color != color || old.light != light;
}

/// Runs the ornament for as long as it is on screen. A phone set to
/// reduce motion gets a still one.
class _Ornament extends StatefulWidget {
  final double size;
  final Widget? child;

  const _Ornament({required this.size, this.child});

  @override
  State<_Ornament> createState() => _OrnamentState();
}

class _OrnamentState extends State<_Ornament>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 36),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: _turn,
        builder: (context, child) => CustomPaint(
          painter: _OrnamentPainter(
            t: _turn.value,
            color: AppColors.gold,
            light: AppColors.goldLight,
          ),
          child: child,
        ),
        child: Center(child: widget.child),
      ),
    );
  }
}

/// A name's number inside a small eight-point star.
class _StarBadge extends StatelessWidget {
  final String label;
  final double size;

  const _StarBadge({required this.label, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _BadgePainter(
          Color.alphaBlend(
            AppColors.gold.withValues(alpha: 0.28),
            AppColors.card,
          ),
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                label,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  final Color color;

  const _BadgePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      _starPath(size.center(Offset.zero), size.shortestSide / 2, 0),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.color != color;
}

/// The ninety-nine names. Search covers the Arabic, the pronunciation,
/// and the English meaning.
class AllahNamesScreen extends ConsumerStatefulWidget {
  const AllahNamesScreen({super.key});

  @override
  ConsumerState<AllahNamesScreen> createState() => _AllahNamesScreenState();
}

class _AllahNamesScreenState extends ConsumerState<AllahNamesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    ref.watch(appThemeProvider);
    final q = _query.trim().toLowerCase();
    final names = kAllahNames.where((name) {
      if (q.isEmpty) return true;
      return name.arabic.contains(_query.trim()) ||
          name.transliteration.toLowerCase().contains(q) ||
          allahNameReading(lang, name).toLowerCase().contains(q) ||
          name.meaning.toLowerCase().contains(q) ||
          allahNameMeaning(lang, name).toLowerCase().contains(q) ||
          '${name.number}' == q;
    }).toList();
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(t(lang, 'namesOfAllah')),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: _Banner(lang: lang, fontFamily: _nameFontFor(ref)),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: TextField(
                key: const ValueKey('names-search'),
                decoration: InputDecoration(
                  hintText: t(lang, 'namesSearch'),
                  hintStyle: TextStyle(color: AppColors.textReadable),
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.gold),
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(26),
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
          ),
          if (names.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                child: Text(
                  translateSalah(lang, 'No names match your search.'),
                  key: const ValueKey('names-search-empty'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textReadable),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: width >= 600 ? 3 : 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 82 + 72 * scale,
              ),
              itemCount: names.length,
              itemBuilder: (context, index) => _NameTile(
                key: ValueKey('allah-name-tile-${names[index].number}'),
                name: names[index],
                lang: lang,
                fontFamily: _nameFontFor(ref),
                order: index,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The top of the list: the ornament turning beside what this page is.
class _Banner extends StatelessWidget {
  final String lang;
  final String fontFamily;

  const _Banner({required this.lang, required this.fontFamily});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [
            Color.lerp(AppColors.card, AppColors.gold, 0.10)!,
            Color.lerp(AppColors.card, AppColors.gold, 0.38)!,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          _Ornament(
            size: 52,
            child: Transform.translate(
              // The letters sit low in the font box, so a plain center
              // leaves the name under the middle of the circle.
              offset: const Offset(0, -6),
              child: Text(
                'الله',
                textDirection: TextDirection.rtl,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontFamily: fontFamily,
                  fontSize: 16,
                  height: 1,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              t(lang, 'namesOfAllahSubtitle'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14.5,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One name in the grid. Tiles rise into place one after another.
class _NameTile extends StatelessWidget {
  final AllahName name;
  final String lang;
  final String fontFamily;
  final int order;

  const _NameTile({
    super.key,
    required this.name,
    required this.lang,
    required this.fontFamily,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final wait = math.min(order, 9) * 45;
    final total = 380 + wait;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(wait / total, 1, curve: Curves.easeOutCubic),
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, (1 - value) * 18),
          child: child,
        ),
      ),
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.45)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('allah-name-${name.number}'),
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AllahNameScreen(name: name)),
            );
          },
          child: Stack(
            children: [
              PositionedDirectional(
                top: 8,
                start: 8,
                child: _StarBadge(
                  label: _nameNumber(lang, name.number),
                  size: 28,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                child: Column(
                  children: [
                    SizedBox(
                      height: 62,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name.arabic,
                            textDirection: TextDirection.rtl,
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontFamily: fontFamily,
                              fontSize: 30,
                              height: 1.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      allahNameLabel(lang, name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Expanded(
                      child: Text(
                        allahNameMeaning(lang, name),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.3,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textReadable,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One name, large. Swipe, or use the arrows, to move through all
/// ninety-nine.
class AllahNameScreen extends ConsumerStatefulWidget {
  final AllahName name;

  const AllahNameScreen({super.key, required this.name});

  @override
  ConsumerState<AllahNameScreen> createState() => _AllahNameScreenState();
}

class _AllahNameScreenState extends ConsumerState<AllahNameScreen> {
  late int _index = kAllahNames.indexOf(widget.name).clamp(0, 98);
  late final PageController _pages = PageController(initialPage: _index);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int index, {bool jump = false}) {
    HapticFeedback.selectionClick();
    if (jump) {
      _pages.jumpToPage(index);
      return;
    }
    _pages.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    ref.watch(appThemeProvider);
    final count = kAllahNames.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(t(lang, 'namesOfAllah')),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: count,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) => _NamePage(
                name: kAllahNames[index],
                lang: lang,
                fontFamily: _nameFontFor(ref),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('allah-name-previous'),
                    tooltip: tq(lang, 'previous'),
                    onPressed: () => _index > 0
                        ? _go(_index - 1)
                        : _go(count - 1, jump: true),
                    icon: const BackButtonIcon(),
                    color: AppColors.gold,
                  ),
                  Expanded(
                    child: Text(
                      '${_nameNumber(lang, _index + 1)} / '
                      '${_nameNumber(lang, count)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('allah-name-next'),
                    tooltip: tq(lang, 'next'),
                    onPressed: () => _index < count - 1
                        ? _go(_index + 1)
                        : _go(0, jump: true),
                    icon: Transform.flip(
                      flipX: true,
                      child: const BackButtonIcon(),
                    ),
                    color: AppColors.gold,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NamePage extends StatelessWidget {
  final AllahName name;
  final String lang;
  final String fontFamily;

  const _NamePage({
    required this.name,
    required this.lang,
    required this.fontFamily,
  });

  void _openVerse(BuildContext context) {
    final parts = name.quran!.split(':');
    final surah = int.tryParse(parts.first);
    final verse = parts.length > 1 ? int.tryParse(parts[1]) : null;
    if (surah == null || verse == null) return;
    openSurahReader(
      context,
      SurahReaderScreen(surahNumber: surah, initialVerse: verse),
    );
  }

  @override
  Widget build(BuildContext context) {
    final duas = kDuaEntries
        .where((entry) => arabicContainsName(entry.arabic, name.arabic))
        .toList();
    final width = MediaQuery.sizeOf(context).width;
    final ornament = math.min(width - 72, 300.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        Center(
          child: _Ornament(
            size: ornament,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(name.number),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 620),
              curve: Curves.easeOutBack,
              builder: (context, value, child) => Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.scale(scale: 0.7 + value * 0.3, child: child),
              ),
              child: Transform.translate(
                // Amiri draws the letters low in their box, so a plain
                // center leaves the name sitting under the middle of
                // the frame.
                offset: Offset(0, -ornament * 0.055),
                child: SizedBox(
                  width: ornament * 0.52,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name.arabic,
                      textDirection: TextDirection.rtl,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontFamily: fontFamily,
                        fontSize: 56,
                        height: 1,
                        color: AppColors.textPrimary,
                        shadows: [
                          Shadow(
                            color: AppColors.gold.withValues(alpha: 0.7),
                            blurRadius: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Center(
          child: _StarBadge(label: _nameNumber(lang, name.number), size: 40),
        ),
        const SizedBox(height: 10),
        if (allahNameReading(lang, name).isNotEmpty)
          Text(
            allahNameReading(lang, name),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.gold,
            ),
          ),
        const SizedBox(height: 6),
        Text(
          allahNameMeaning(lang, name),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            height: 1.4,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (!allahNamesUseLocalMeaning(lang)) ...[
          const SizedBox(height: 6),
          Text(
            t(lang, 'duaTranslationPending'),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.textReadable),
          ),
        ],
        const SizedBox(height: 18),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _SourcePill(
              icon: Icons.menu_book_rounded,
              label: t(lang, 'namesListed'),
            ),
            if (name.quran != null)
              _SourcePill(
                key: const ValueKey('allah-name-verse'),
                icon: Icons.auto_stories_rounded,
                label: t(lang, 'namesAlsoIn').replaceAll('{ref}', name.quran!),
                onTap: () => _openVerse(context),
              ),
          ],
        ),
        if (duas.isNotEmpty) ...[
          const SizedBox(height: 26),
          Text(
            t(lang, 'namesUsedIn'),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < duas.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _DuaLink(
                entry: duas[i],
                entries: duas,
                index: i,
                lang: lang,
              ),
            ),
        ],
      ],
    );
  }
}

/// Where the name is from. With [onTap] it opens that verse.
class _SourcePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _SourcePill({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final linked = onTap != null;
    return Material(
      color: linked
          ? Color.lerp(AppColors.card, AppColors.gold, 0.22)
          : AppColors.card,
      shape: StadiumBorder(
        side: BorderSide(
          color: AppColors.gold.withValues(alpha: linked ? 0.9 : 0.4),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: AppColors.gold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.3,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                if (linked) ...[
                  const SizedBox(width: 4),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.gold,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DuaLink extends StatelessWidget {
  final DuaEntry entry;
  final List<DuaEntry> entries;
  final int index;
  final String lang;

  const _DuaLink({
    required this.entry,
    required this.entries,
    required this.index,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.gold.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                DuaEntryDetailScreen(entries: entries, initialIndex: index),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                Icons.volunteer_activism_rounded,
                size: 20,
                color: AppColors.gold,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  entry.displayTitle(lang),
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.35,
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

/// Small chips for the names that appear in one du'a's Arabic.
class NamesInDua extends ConsumerWidget {
  final String arabic;

  const NamesInDua({super.key, required this.arabic});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    final names = namesInArabic(arabic);
    if (names.isEmpty) return const SizedBox.shrink();
    return Column(
      children: [
        const SizedBox(height: 16),
        Text(
          t(lang, 'namesInThisDua'),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textReadable,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final name in names)
              ActionChip(
                key: ValueKey('dua-name-${name.number}'),
                label: Text(allahNameLabel(lang, name)),
                backgroundColor: AppColors.card,
                side: BorderSide(color: AppColors.gold.withValues(alpha: 0.6)),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AllahNameScreen(name: name),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
