import io, re
base = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib"
p = base + r"\features\onboarding\screens\intro_screen.dart"
s = io.open(p, encoding="utf-8").read()

def rep(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)

rep("import 'package:flutter/material.dart' hide Text;", "import 'dart:math' as math;\n\nimport 'package:flutter/material.dart' hide Text;")
rep("import '../../../core/utils/system_insets.dart';", "import '../../../core/utils/system_insets.dart';\nimport '../../../core/widgets/app_logo.dart';")
rep("static const _pageCount = 2;", "static const _pageCount = 3;")
rep("                    const _LanguagePage(),\n", "                    const _LanguagePage(),\n                    const _MajorUpdatePage(),\n")
rep("if (_page == 0)", "if (_page < _pageCount - 1)")
rep("class _Dots extends StatelessWidget {", r"""// ── Major update announcement ─────────────────────────────────────────────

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
        padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),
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
            for (var i = 0; i < rows.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _UpdateRow(
                  icon: rows[i].$1,
                  title: rows[i].$2,
                  body: rows[i].$3,
                )
                    .animate()
                    .fadeIn(delay: (950 + i * 140).ms, duration: 380.ms)
                    .slideX(begin: 0.12, end: 0, curve: Curves.easeOutCubic),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.gold, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ],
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

class _Dots extends StatelessWidget {""")
io.open(p, "w", encoding="utf-8", newline="").write(s)

# translations
p = base + r"\l10n\salah_phrases_extra.dart"
s = io.open(p, encoding="utf-8").read()
new = r"""  'MAJOR UPDATE': [
    'تحديث كبير',
    'MISE À JOUR MAJEURE',
    'GRAN ACTUALIZACIÓN',
    'GROSSES UPDATE',
    'BÜYÜK GÜNCELLEME',
    'بڑی اپ ڈیٹ',
    'PEMBARUAN BESAR',
    'KEMAS KINI BESAR',
    'बड़ा अपडेट',
    'বড় আপডেট',
    'به‌روزرسانی بزرگ',
    'БОЛЬШОЕ ОБНОВЛЕНИЕ',
    '重大更新',
    'SASISHO KUBWA',
  ],
  'The Muslim Man is all new': [
    'The Muslim Man بحلّة جديدة كليًا',
    'The Muslim Man fait peau neuve',
    'The Muslim Man es totalmente nuevo',
    'The Muslim Man ist ganz neu',
    'The Muslim Man baştan sona yenilendi',
    'The Muslim Man اب بالکل نیا ہے',
    'The Muslim Man kini serba baru',
    'The Muslim Man kini serba baharu',
    'The Muslim Man अब बिल्कुल नया है',
    'The Muslim Man এখন সম্পূর্ণ নতুন',
    'The Muslim Man کاملاً تازه شده است',
    'The Muslim Man полностью обновлён',
    'The Muslim Man 全新升级',
    'The Muslim Man ni mpya kabisa',
  ],
  'Salah, Quran, Du\'a, and Seerah. All in one app.': [
    'الصلاة والقرآن والدعاء والسيرة. كلها في تطبيق واحد.',
    'Salah, Coran, du\'a et Sîra. Le tout dans une seule application.',
    'Salah, Corán, du\'a y Sira. Todo en una sola aplicación.',
    'Salah, Koran, Du\'a und Sira. Alles in einer App.',
    'Namaz, Kuran, dua ve Siyer. Hepsi tek uygulamada.',
    'نماز، قرآن، دعا، اور سیرت۔ سب ایک ہی ایپ میں۔',
    'Salat, Al-Qur\'an, Doa, dan Seerah. Semua dalam satu aplikasi.',
    'Solat, Al-Quran, Doa, dan Seerah. Semuanya dalam satu aplikasi.',
    'नमाज़, क़ुरआन, दुआ, और सीरत। सब एक ही ऐप में।',
    'নামাজ, কুরআন, দোয়া, এবং সীরাত। সব এক অ্যাপে।',
    'نماز، قرآن، دعا، و سیره. همه در یک برنامه.',
    'Намаз, Коран, дуа и сира. Всё в одном приложении.',
    '礼拜、古兰经、杜阿和先知生平。尽在一个应用中。',
    'Sala, Qur\'an, dua, na Sira. Vyote katika programu moja.',
  ],
"""
anchor = "  'Watch the tour?': ["
assert s.count(anchor) == 1
for k in ["'MAJOR UPDATE':", "'The Muslim Man is all new':", "All in one app.':"]:
    assert k not in s, k
s = s.replace(anchor, new + anchor)
io.open(p, "w", encoding="utf-8", newline="").write(s)

# preview switch
p = base + r"\main.dart"
s = io.open(p, encoding="utf-8").read()
a = "    needsOnboarding = onboardingInfo.needsOnboarding;\n"
assert s.count(a) == 1
s = s.replace(a, "    // `--dart-define=PREVIEW_INTRO=true` replays the intro for a look at it\n    // on a device that has already been through it. Never set in releases.\n    needsOnboarding =\n        onboardingInfo.needsOnboarding ||\n        const bool.fromEnvironment('PREVIEW_INTRO');\n")
io.open(p, "w", encoding="utf-8", newline="").write(s)
print("ok")
