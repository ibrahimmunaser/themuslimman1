import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../../../core/theme/app_colors.dart';

/// Rotating "Did you know / Miracles / Prophecies" cards, mirroring the
/// website widgets: all three fade out together, swap to a new random
/// entry, and fade back in every [_displayDuration].
const _displayDuration = Duration(seconds: 15);
const _fadeDuration = Duration(milliseconds: 600);

class _Entry {
  const _Entry(this.text, this.extra, this.tag, this.ref);
  final String text;
  final String extra; // prophecy fulfillment
  final String tag; // category / type
  final String ref;
}

class ProphetFactsSection extends StatefulWidget {
  const ProphetFactsSection({super.key, required this.lang});
  final String lang;

  @override
  State<ProphetFactsSection> createState() => _ProphetFactsSectionState();
}

class _ProphetFactsSectionState extends State<ProphetFactsSection> {
  final _rand = Random();
  Map<String, List<_Entry>> _data = {};
  Map<String, int> _index = {'facts': 0, 'miracles': 0, 'prophecies': 0};
  bool _visible = true;
  Timer? _timer;
  String _loadedLang = '';
  Map<String, String> _ph = {};

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(_displayDuration, (_) => _cycle());
  }

  @override
  void didUpdateWidget(covariant ProphetFactsSection old) {
    super.didUpdateWidget(old);
    if (old.lang != widget.lang) _load();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _suffix =>
      (widget.lang == 'ar' || widget.lang == 'fr') ? '-${widget.lang}' : '';

  /// Hadith-collection names for the languages that do not use the Latin
  /// script, so a source line is not the only English left on the card.
  /// Order matters: longest names first.
  static const _refNames = <String, List<(String, String)>>{
    'ar': [
      ('Bukhari & Muslim', 'البخاري ومسلم'),
      ('Abu Dawud', 'أبو داود'),
      ('Ibn Majah', 'ابن ماجه'),
      ("Qur'an", 'القرآن'),
      ('Bukhari', 'البخاري'),
      ('Muslim', 'مسلم'),
      ('Tirmidhi', 'الترمذي'),
      ('Ahmad', 'أحمد'),
      ('Tabarani', 'الطبراني'),
    ],
    'fa': [
      ('Bukhari & Muslim', 'بخاری و مسلم'),
      ('Abu Dawud', 'ابوداود'),
      ('Ibn Majah', 'ابن ماجه'),
      ("Qur'an", 'قرآن'),
      ('Bukhari', 'بخاری'),
      ('Muslim', 'مسلم'),
      ('Tirmidhi', 'ترمذی'),
      ('Ahmad', 'احمد'),
      ('Tabarani', 'طبرانی'),
    ],
    'ur': [
      ('Bukhari & Muslim', 'بخاری و مسلم'),
      ('Abu Dawud', 'ابو داؤد'),
      ('Ibn Majah', 'ابن ماجہ'),
      ("Qur'an", 'قرآن'),
      ('Bukhari', 'بخاری'),
      ('Muslim', 'مسلم'),
      ('Tirmidhi', 'ترمذی'),
      ('Ahmad', 'احمد'),
      ('Tabarani', 'طبرانی'),
    ],
    'ru': [
      ('Bukhari & Muslim', 'Бухари и Муслим'),
      ('Abu Dawud', 'Абу Дауд'),
      ('Ibn Majah', 'Ибн Маджа'),
      ("Qur'an", 'Коран'),
      ('Bukhari', 'Бухари'),
      ('Muslim', 'Муслим'),
      ('Tirmidhi', 'Тирмизи'),
      ('Ahmad', 'Ахмад'),
      ('Tabarani', 'Табарани'),
    ],
    'zh': [
      ('Bukhari & Muslim', '布哈里和穆斯林'),
      ('Abu Dawud', '艾布·达乌德'),
      ('Ibn Majah', '伊本·马哲'),
      ("Qur'an", '古兰经'),
      ('Bukhari', '布哈里'),
      ('Muslim', '穆斯林'),
      ('Tirmidhi', '提尔米济'),
      ('Ahmad', '艾哈迈德'),
      ('Tabarani', '塔巴拉尼'),
    ],
    'hi': [
      ('Bukhari & Muslim', 'बुख़ारी और मुस्लिम'),
      ('Abu Dawud', 'अबू दाऊद'),
      ('Ibn Majah', 'इब्न माजा'),
      ("Qur'an", 'क़ुरआन'),
      ('Bukhari', 'बुख़ारी'),
      ('Muslim', 'मुस्लिम'),
      ('Tirmidhi', 'तिरमिज़ी'),
      ('Ahmad', 'अहमद'),
      ('Tabarani', 'तबरानी'),
    ],
    'bn': [
      ('Bukhari & Muslim', 'বুখারী ও মুসলিম'),
      ('Abu Dawud', 'আবু দাউদ'),
      ('Ibn Majah', 'ইবনে মাজাহ'),
      ("Qur'an", 'কুরআন'),
      ('Bukhari', 'বুখারী'),
      ('Muslim', 'মুসলিম'),
      ('Tirmidhi', 'তিরমিযী'),
      ('Ahmad', 'আহমদ'),
      ('Tabarani', 'তাবারানী'),
    ],
  };

  String _ref(String r) {
    var out = r
        .replaceAll('Sahih al-Bukhari and Sahih Muslim', 'Bukhari & Muslim')
        .replaceAll('Sahih al-Bukhari; Sahih Muslim', 'Bukhari & Muslim')
        .replaceAll('Sahih al-Bukhari', 'Bukhari')
        .replaceAll('Sahih Muslim', 'Muslim')
        .replaceAll('Sunan Abi Dawud', 'Abu Dawud')
        .replaceAll('Sunan at-Tirmidhi', 'Tirmidhi')
        .replaceAll('Jamiʿ al-Tirmidhi', 'Tirmidhi')
        .replaceAll('Jami‘ at-Tirmidhi', 'Tirmidhi');
    final names = _refNames[widget.lang];
    if (names != null) {
      for (final (en, local) in names) {
        out = out.replaceAll(en, local);
      }
    }
    return out.trim();
  }

  Future<void> _load() async {
    final lang = widget.lang;
    var ph = <String, String>{};
    if (lang != 'en' && lang != 'ar' && lang != 'fr') {
      try {
        final raw = await rootBundle.loadString('assets/facts/i18n/$lang.json');
        ph = (jsonDecode(raw) as Map).cast<String, String>();
      } catch (_) {}
    }
    String x(String s) => ph[s] ?? s;
    final out = <String, List<_Entry>>{};
    for (final n in ['facts', 'miracles', 'prophecies']) {
      final raw = await rootBundle.loadString('assets/facts/$n$_suffix.json');
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      out[n] = list.map((m) {
        switch (n) {
          case 'facts':
            return _Entry(
              x('${m['clean_fact'] ?? ''}'),
              '',
              x('${m['category'] ?? ''}'),
              _ref('${m['reference'] ?? ''}'),
            );
          case 'miracles':
            return _Entry(
              x('${m['fact'] ?? ''}'),
              '',
              x('${m['type'] ?? ''}'),
              _ref('${m['reference'] ?? ''}'),
            );
          default:
            return _Entry(
              x('${m['fact'] ?? ''}'),
              x('${m['fulfillment'] ?? ''}'),
              '',
              _ref('${m['reference'] ?? ''}'),
            );
        }
      }).toList();
    }
    if (!mounted) return;
    setState(() {
      _ph = ph;
      _data = out;
      _loadedLang = lang;
      _index = {
        for (final e in out.entries)
          e.key: _rand.nextInt(max(1, e.value.length)),
      };
    });
  }

  Future<void> _cycle() async {
    if (!mounted || _data.isEmpty) return;
    setState(() => _visible = false);
    await Future.delayed(_fadeDuration);
    if (!mounted) return;
    setState(() {
      for (final e in _data.entries) {
        if (e.value.length < 2) continue;
        var i = _index[e.key] ?? 0;
        while (i == _index[e.key]) {
          i = _rand.nextInt(e.value.length);
        }
        _index[e.key] = i;
      }
      _visible = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_data.isEmpty || _loadedLang.isEmpty) return const SizedBox.shrink();
    final isAr = widget.lang == 'ar';
    final isFr = widget.lang == 'fr';
    final isRtl = isAr || widget.lang == 'ur' || widget.lang == 'fa';
    String tr(String en, String ar, String fr) {
      if (isAr) return ar;
      if (isFr) return fr;
      final base = en.endsWith('?') ? en : en;
      final key = {
        'DID YOU KNOW?': 'Did You Know?',
        'MIRACLES OF THE PROPHET ﷺ': 'Miracles of the Prophet ﷺ',
        'PROPHECIES OF THE PROPHET ﷺ': 'Prophecies of the Prophet ﷺ',
      }[base];
      final translated = key == null ? null : _ph[key];
      final text = translated ?? base;
      // Turkish has dotted/dotless I: plain toUpperCase() turns "i" into "I".
      if (widget.lang == 'tr') {
        return text
            .replaceAll('i', '\u0130')
            .replaceAll('\u0131', 'I')
            .toUpperCase();
      }
      return text.toUpperCase();
    }

    Widget card({required String key, required String title}) {
      final list = _data[key]!;
      final e = list[(_index[key] ?? 0).clamp(0, list.length - 1)];
      return _FactCard(
        title: title,
        accent: AppColors.gold,
        bg: AppColors.card,
        textColor: AppColors.textPrimary,
        subColor: AppColors.textSecondary,
        entry: e,
        visible: _visible,
        rtl: isRtl,
      );
    }

    return Column(
      children: [
        card(
          key: 'facts',
          title: tr('DID YOU KNOW?', 'هل تعلم؟', 'LE SAVIEZ-VOUS ?'),
        ),
        const SizedBox(height: 12),
        card(
          key: 'miracles',
          title: tr(
            'MIRACLES OF THE PROPHET ﷺ',
            'معجزات النبي ﷺ',
            'MIRACLES DU PROPHÈTE ﷺ',
          ),
        ),
        const SizedBox(height: 12),
        card(
          key: 'prophecies',
          title: tr(
            'PROPHECIES OF THE PROPHET ﷺ',
            'نبوءات النبي ﷺ',
            'PROPHÉTIES DU PROPHÈTE ﷺ',
          ),
        ),
      ],
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({
    required this.title,
    required this.accent,
    required this.bg,
    required this.textColor,
    required this.subColor,
    required this.entry,
    required this.visible,
    required this.rtl,
  });

  final String title;
  final Color accent;
  final Color bg;
  final Color textColor;
  final Color subColor;
  final _Entry entry;
  final bool visible;
  final bool rtl;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '✦',
                style: TextStyle(color: AppColors.textOn(accent), fontSize: 14),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textOn(accent),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: _fadeDuration,
            curve: Curves.easeInOut,
            child: Directionality(
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A fixed-height box (not just maxLines) so a short fact
                    // takes the same space as a long one — this section
                    // lives inside a page that's scaled to fit the screen
                    // with no scrolling, so if one entry's height could
                    // differ from the next, the whole page would visibly
                    // resize itself every 15 seconds as entries rotate.
                    SizedBox(
                      height: 4 * 13 * 1.45,
                      child: Text(
                        entry.text,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                    if (entry.extra.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 2 * 13 * 1.45,
                        child: Text(
                          entry.extra,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: subColor,
                            fontSize: 13,
                            height: 1.45,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (entry.tag.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              entry.tag,
                              style: TextStyle(
                                color: AppColors.textOn(accent),
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        if (entry.ref.isNotEmpty)
                          Text(
                            '· ${entry.ref}',
                            style: TextStyle(color: subColor, fontSize: 10),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
