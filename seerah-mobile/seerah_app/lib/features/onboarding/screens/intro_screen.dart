import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/providers/dua_feature_intro_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/app_theme_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_options.dart';
import '../../../core/utils/system_insets.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../l10n/app_strings.dart';
import '../../tour/app_tour.dart';
import 'setup_permissions_page.dart';

/// Forced, one-time intro funnel shown before the app is usable — see
/// onboarding_provider.dart for how app_router routes here and leaves.
///
/// Opens on a language picker — selecting one immediately calls
/// [CourseLangNotifier.setLang], which is the single source of truth every
/// `Text` in the app already watches (see localized_text.dart), so the
/// rest of this funnel AND the app itself switch language right away, not
/// just a label on this one screen. Then five feature pages (Salah/Adhan,
/// Quran, Du'a reminders, Seerah, 15 languages) and a forced theme-pick
/// page.
///
/// The Du'a-reminders page is the same feature spotlighted standalone at
/// `/whats-new/dua` for devices that already have the app (see
/// app_router.dart + dua_feature_intro_provider.dart) — a brand-new install
/// going through this funnel sees it folded in right here instead, so
/// [_finish] below marks that flag seen too once this funnel completes.
///
/// Fresh installs get "Welcome" framing on the feature pages; a device
/// updating into this build gets the same pages with "What's new" framing
/// instead (same body copy either way — these ARE new to a returning user
/// too, since they're the whole reason this funnel exists). The theme page
/// at the end must be passed through before continuing — the user's
/// existing theme (if any) is already pre-selected, so "forced" means
/// "must see this screen," not "must pick something different."
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final _controller = PageController();
  int _page = 0;

  /// Language, what's new, setup (permissions + city), then the tour question.
  static const _pageCount = 4;

  /// The pages that end in "Next". Setup and the tour question have their
  /// own buttons.
  static const _pagesWithNext = 2;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    HapticFeedback.selectionClick();
    if (_page >= _pageCount - 1) return;
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _leave({required bool watchTour}) async {
    await markOnboardingIntroSeen(ref);
    await markDuaFeatureIntroSeen(ref);
    // Watch always plays the tour, including on a device that already
    // finished it. Skip marks it seen so it does not start on its own.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyAppTourSeen, !watchTour);
    if (!mounted) return;
    final container = ProviderScope.containerOf(context);
    context.go('/salah');
    if (!watchTour) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(appTourProvider.notifier).start();
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          minimum: EdgeInsets.only(bottom: bottomSystemInset(context)),
          child: Column(
            children: [
              const SizedBox(height: 12),
              _Dots(count: _pageCount, index: _page),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    const _LanguagePage(),
                    const _MajorUpdatePage(),
                    SetupPermissionsPage(
                      onContinue: _next,
                      applyDuaDefaults: ref.watch(
                        onboardingIsNewInstallProvider,
                      ),
                    ),
                    _TourAsk(
                      onWatch: () => _leave(watchTour: true),
                      onSkip: () => _leave(watchTour: false),
                    ),
                  ],
                ),
              ),
              if (_page < _pagesWithNext)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: Row(
                    children: [
                      const Spacer(),
                      SizedBox(
                        width: 150,
                        child: ElevatedButton(
                          onPressed: _next,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gold,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                          ),
                          child: Text(
                            t(lang, 'next'),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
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

// ── Page indicator dots ──────────────────────────────────────────────────
class _TourAsk extends StatelessWidget {
  const _TourAsk({required this.onWatch, required this.onSkip});

  final VoidCallback onWatch;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 16),
      child: Column(
        children: [
          const Spacer(),
          Icon(Icons.tips_and_updates_outlined, color: AppColors.gold, size: 56),
          const SizedBox(height: 20),
          Text(
            'Watch the tour?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'A short look at Salah, Quran, Du\'a, and Seerah. It plays by itself.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 16,
              height: 1.4,
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.onGold,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: onWatch,
              child: const Text(
                'Watch',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onSkip,
              child: Text(
                'Skip',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


// ── Major update announcement ─────────────────────────────────────────────

/// Shown right before the tour question: a short, animated announcement that
/// this build is a major update (or a welcome, on a fresh install).
class _MajorUpdatePage extends ConsumerWidget {
  const _MajorUpdatePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    final isNewInstall = ref.watch(onboardingIsNewInstallProvider);
    final rows = <(IconData, String, String)>[
      (Icons.mosque_rounded, 'Salah', 'Prayer times, alerts, and Qibla.'),
      (
        Icons.auto_stories_rounded,
        'Quran',
        'Read, count, and keep a daily goal.',
      ),
      (
        Icons.volunteer_activism_rounded,
        'Du\'a',
        'Search, loved ones, and daily dhikr.',
      ),
      (
        Icons.menu_book_rounded,
        t(lang, 'navSeerah'),
        'The life of the Prophet ﷺ in 100 parts.',
      ),
    ];
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _UpdateEmblem(),
            const SizedBox(height: 18),
            if (!isNewInstall) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldFaded,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.gold.withValues(alpha: 0.45),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.gold,
                      size: 14,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'MAJOR UPDATE',
                        style: TextStyle(
                          color: AppColors.gold,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 350.ms, duration: 350.ms)
                  .scaleXY(begin: 0.8, end: 1, curve: Curves.easeOutBack),
              const SizedBox(height: 14),
            ],
            Text(
              isNewInstall
                  ? 'Welcome to The Muslim Man'
                  : 'The Muslim Man is all new',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            )
                .animate()
                .fadeIn(delay: 500.ms, duration: 450.ms)
                .slideY(begin: 0.25, end: 0, curve: Curves.easeOutCubic)
                .then(delay: 300.ms)
                .shimmer(
                  duration: 1400.ms,
                  color: AppColors.gold.withValues(alpha: 0.9),
                ),
            const SizedBox(height: 10),
            Text(
              'Salah, Quran, Du\'a, and Seerah. All in one app.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 15.5,
                height: 1.45,
              ),
            ).animate().fadeIn(delay: 750.ms, duration: 450.ms),
            const SizedBox(height: 22),
            for (var r = 0; r < 2; r++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = 0; c < 2; c++) ...[
                        if (c == 1) const SizedBox(width: 10),
                        Expanded(
                          child: _UpdateRow(
                            icon: rows[r * 2 + c].$1,
                            title: rows[r * 2 + c].$2,
                            body: rows[r * 2 + c].$3,
                          )
                              .animate()
                              .fadeIn(
                                delay: (950 + (r * 2 + c) * 140).ms,
                                duration: 380.ms,
                              )
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UpdateRow extends StatelessWidget {
  const _UpdateRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.gold, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// The logo inside a slowly turning eight-pointed star, on a soft glow.
class _UpdateEmblem extends StatelessWidget {
  const _UpdateEmblem();

  static const _size = 172.0;

  @override
  Widget build(BuildContext context) {
    final gold = AppColors.gold;
    return SizedBox(
      width: _size,
      height: _size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  gold.withValues(alpha: 0.34),
                  gold.withValues(alpha: 0.10),
                  gold.withValues(alpha: 0),
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(
                begin: 0.86,
                end: 1.06,
                duration: 2200.ms,
                curve: Curves.easeInOut,
              ),
          CustomPaint(
            size: const Size.square(_size * 0.86),
            painter: _StarPainter(gold.withValues(alpha: 0.75), 1.6),
          ).animate(onPlay: (c) => c.repeat()).rotate(duration: 28.seconds),
          CustomPaint(
            size: const Size.square(_size * 0.66),
            painter: _StarPainter(gold.withValues(alpha: 0.35), 1.2),
          )
              .animate(onPlay: (c) => c.repeat())
              .rotate(begin: 0, end: -1, duration: 40.seconds),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: gold.withValues(alpha: 0.45),
                  blurRadius: 26,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: const AppLogo(size: 76, borderRadius: 22),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(duration: 500.ms)
        .scaleXY(begin: 0.6, end: 1, duration: 800.ms, curve: Curves.easeOutBack);
  }
}

/// Two squares, one turned 45 degrees: the eight-pointed star.
class _StarPainter extends CustomPainter {
  _StarPainter(this.color, this.stroke);

  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeJoin = StrokeJoin.round;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    for (final turn in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = turn + math.pi / 4 + i * math.pi / 2;
        final pt = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.color != color || old.stroke != stroke;
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;
  const _Dots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (i) {
        final active = i == index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          width: active ? 20 : 6,
          height: 6,
          decoration: BoxDecoration(
            color: active ? AppColors.gold : AppColors.border,
            borderRadius: BorderRadius.circular(3),
          ),
        );
      }),
    );
  }
}

// ── Feature page ──────────────────────────────────────────────────────────

class _FeaturePage extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final bool isNew;
  final String title;
  final String description;

  const _FeaturePage({
    required this.icon,
    required this.iconColor,
    required this.isNew,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isNew) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.goldFaded,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
                ),
                child: Text(
                  'NEW',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 22),
            ],
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(color: iconColor.withValues(alpha: 0.3)),
              ),
              child: Icon(icon, color: iconColor, size: 38),
            ),
            const SizedBox(height: 28),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 23,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14.5,
                height: 1.55,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),
    );
  }
}

// ── Language pick page ───────────────────────────────────────────────────

/// First page of the funnel. Selecting a language calls
/// [CourseLangNotifier.setLang] immediately — same call the Account/
/// Settings language switcher makes — so it's not just cosmetic on this
/// screen: every other `Text` in the app (including the rest of this very
/// funnel) re-renders in that language right away, and it's persisted the
/// same as any other language change. Defaults to whatever's already
/// selected (English on a fresh install), so — like the theme page —
/// "forced" means "must see this screen," not "must pick something else."
class _LanguagePage extends ConsumerWidget {
  const _LanguagePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(courseLangProvider);
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Icon(
            Icons.language_rounded,
            color: AppColors.gold,
            size: 38,
          ),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Text(
                'Choose Your Language',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'The app will be shown in this language. You can always '
                'change it later in Settings.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            itemCount: kCourseLangOptions.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final option = kCourseLangOptions[i];
              final isSelected = option.code == selected;
              return InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(courseLangProvider.notifier).setLang(option.code);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? AppColors.gold : AppColors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        option.flag,
                        style: const TextStyle(fontSize: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          option.label,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.gold
                                : AppColors.textPrimary,
                            fontSize: 14.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.gold,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ── Theme pick page ──────────────────────────────────────────────────────

class _ThemePage extends ConsumerWidget {
  const _ThemePage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(appThemeProvider);
    final lang = ref.watch(courseLangProvider);
    return Column(
      children: [
        const SizedBox(height: 8),
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.14),
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
          ),
          child: Icon(Icons.palette_outlined, color: AppColors.gold, size: 38),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              Text(
                'Make It Yours',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Pick a color theme to get started. You can always change '
                'it later in Settings.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: kAppThemeOptions.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.4,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, i) {
                final option = kAppThemeOptions[i];
                final isSelected = option.id == selected;
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    ref.read(appThemeProvider.notifier).setTheme(option.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: option.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? option.accent : option.cardNav,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: option.accent,
                            shape: BoxShape.circle,
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color:
                                      option.accent.computeLuminance() > 0.5
                                      ? Colors.black
                                      : Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t(lang, option.labelKey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: option.mainText,
                              fontSize: 12,
                              fontWeight: isSelected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
