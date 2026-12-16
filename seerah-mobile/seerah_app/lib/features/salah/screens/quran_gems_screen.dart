import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/surah_names.dart';
import '../quran_gems.dart';
import '../utils/quran_l10n.dart';
import 'surah_reader_screen.dart';

/// A grid of themes. Each tile opens the verses that speak about it.
class QuranGemsScreen extends StatelessWidget {
  const QuranGemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = quranLang(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                qc(context, 'quranicGems'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.diamond, color: Color(0xFF7C4DFF), size: 22),
            const Icon(
              Icons.diamond_outlined,
              color: Color(0xFF80DEEA),
              size: 16,
            ),
          ],
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 14,
          mainAxisExtent: 112,
        ),
        itemCount: orderedQuranGems.length,
        itemBuilder: (context, index) {
          final gem = orderedQuranGems[index];
          return _GemTile(
            gem: gem,
            label: gem.name(lang),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => QuranGemDetailScreen(gem: gem),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _GemTile extends StatelessWidget {
  final QuranGem gem;
  final String label;
  final VoidCallback onTap;

  const _GemTile({required this.gem, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fill = Color.alphaBlend(
      gem.color.withValues(alpha: 0.34),
      const Color(0xFF101214),
    );
    return Material(
      color: fill,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        key: ValueKey('gem-${gem.id}'),
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      gem.wordAllah
                          ? Text(
                              'الله',
                              textDirection: TextDirection.rtl,
                              style: TextStyle(
                                color: gem.color,
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1,
                              ),
                            )
                          : gem.id == 'rope'
                          ? _RopeMark(size: 32, color: gem.color)
                          : Icon(gem.icon, size: 32, color: gem.color),
                      const SizedBox(height: 8),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          color: AppColors.textPrimary,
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
    );
  }
}

/// The verses gathered under one gem. Tapping a row opens that ayah.
class QuranGemDetailScreen extends StatelessWidget {
  final QuranGem gem;

  const QuranGemDetailScreen({super.key, required this.gem});

  @override
  Widget build(BuildContext context) {
    final lang = quranLang(context);
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: Text(gem.name(lang))),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: gem.verses.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final verse = gem.verses[index];
          final surah = verse.$1;
          final ayah = verse.$2;
          return Card(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: gem.color.withValues(alpha: 0.7)),
            ),
            child: ListTile(
              key: ValueKey('gem-verse-$surah-$ayah'),
              onTap: () {
                openSurahReader(
                  context,
                  SurahReaderScreen(
                    surahNumber: surah,
                    initialVerse: ayah,
                    verseByVerse: true,
                  ),
                );
              },
              leading: CircleAvatar(
                backgroundColor: gem.color,
                child: gem.id == 'rope'
                    ? const _RopeMark(size: 20, color: Color(0xFF1A1A1A))
                    : Icon(
                        gem.wordAllah ? Icons.auto_awesome : gem.icon,
                        color: const Color(0xFF1A1A1A),
                        size: 20,
                      ),
              ),
              title: Text(
                surahNameFor(
                  surah,
                  lang,
                  (surahNames[lang] ?? surahNames['id']!)[surah - 1],
                ),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text('${qc(context, 'verse')} $ayah'),
              trailing: Icon(Icons.chevron_right, color: AppColors.gold),
            ),
          );
        },
      ),
    );
  }
}

/// A looped rope, so the tile is not read as a charger cable.
class _RopeMark extends StatelessWidget {
  final double size;
  final Color color;

  const _RopeMark({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _RopePainter(color),
    );
  }
}

class _RopePainter extends CustomPainter {
  final Color color;

  _RopePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.shortestSide * 0.12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = size.width;
    final h = size.height;
    // A hitch: a standing end, a loop, and a free end leaving the knot.
    final path = Path()
      ..moveTo(w * 0.06, h * 0.62)
      ..lineTo(w * 0.3, h * 0.58)
      ..cubicTo(w * 0.3, h * 0.22, w * 0.78, h * 0.18, w * 0.78, h * 0.48)
      ..cubicTo(w * 0.78, h * 0.78, w * 0.38, h * 0.82, w * 0.4, h * 0.5)
      ..lineTo(w * 0.94, h * 0.36);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RopePainter oldDelegate) =>
      oldDelegate.color != color;
}
