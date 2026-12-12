// QA audit (Seerah section): translation coverage in all 15 languages for
// every string the Seerah screens can show -- UI keys, part and era titles,
// reference data, Prophet facts -- and the placeholders inside them.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/core/data/parts_data.dart';
import 'package:seerah_app/features/reference/data/reference_data.dart';
import 'package:seerah_app/l10n/app_strings.dart';
import 'package:seerah_app/l10n/course_langs.dart';
import 'package:seerah_app/l10n/course_numbers.dart';
import 'package:seerah_app/l10n/course_packs.dart';
import 'package:seerah_app/l10n/salah_phrases.dart';

/// Source folders / files that make up the Seerah tab and the screens it
/// opens (hub, lessons, part + every tab, resources, references, progress,
/// quiz history, certificate, pricing, landing / welcome).
const _scopeFiles = <String>[
  'lib/features/course',
  'lib/features/resources',
  'lib/features/reference/screens',
  'lib/features/progress',
  'lib/features/quiz',
  'lib/features/certificate',
  'lib/features/pricing',
  'lib/features/home',
  'lib/features/profiles',
  'lib/core/widgets/profile_avatar_button.dart',
  'lib/features/shell/app_shell.dart',
];

final _keyCall = RegExp(
  "\\bt[vV]?\\(\\s*[\\w\\.\\(\\)]+?\\s*,\\s*'([A-Za-z0-9_]+)'",
);
final _keyField = RegExp("\\b\\w*[kK]ey\\s*:\\s*'([A-Za-z][A-Za-z0-9_]+)'");

Set<String> _keysInScope() {
  final keys = <String>{};
  void scan(File f) {
    if (!f.path.endsWith('.dart')) return;
    final src = f.readAsStringSync();
    for (final m in _keyCall.allMatches(src)) {
      keys.add(m.group(1)!);
    }
    for (final m in _keyField.allMatches(src)) {
      keys.add(m.group(1)!);
    }
  }

  for (final p in _scopeFiles) {
    final type = FileSystemEntity.typeSync(p);
    if (type == FileSystemEntityType.directory) {
      for (final e in Directory(p).listSync(recursive: true)) {
        if (e is File) scan(e);
      }
    } else if (type == FileSystemEntityType.file) {
      scan(File(p));
    }
  }
  // `key: 'facts'` style map keys that are not string-table keys.
  keys.removeAll(const {'facts', 'miracles', 'prophecies'});
  return keys;
}

final _placeholder = RegExp(r'\{(\w+)\}');
Set<String> _placeholders(String s) =>
    _placeholder.allMatches(s).map((m) => m.group(1)!).toSet();

/// Text that is legitimately the same in every language.
bool _sameByDesign(String s) =>
    !RegExp(r'[A-Za-z]{3,}').hasMatch(s) ||
    const {'OK', 'Quiz', 'Audio', 'Video', 'Radio', 'Info'}.contains(s);

const _latinLangs = {'fr', 'id', 'ms', 'sw', 'es', 'de', 'tr'};

/// Words that are genuinely written the same as English in some Latin-script
/// languages (loanwords, brand / proper terms).
bool _sameWordsOk(String lang, String key) {
  if (!_latinLangs.contains(lang)) return false;
  const same = {
    'standard',
    'pause',
    'briefings',
    'question',
    'jazakAllahKhayran',
    'navSeerah',
    'navSalah',
    'navQuran',
    'eras',
    'duaTabTitle',
    'medium',
    'mindmaps',
    'videos',
    'name',
    'student',
    'infographics',
  };
  return same.contains(key);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final langs = kCourseLangOptions.map((o) => o.code).toList();
  final others = langs.where((l) => l != 'en').toList();

  test('inventory: the audit sees the keys the Seerah screens use', () {
    final keys = _keysInScope();
    expect(keys.length, greaterThan(250));
    // A key a screen calls but app_strings has no entry for would render the
    // raw key name to the user.
    final missing = [
      for (final k in keys)
        if (t('en', k) == k && !k.contains(' ')) k,
    ]..sort();
    expect(missing, isEmpty, reason: 'keys with no entry: $missing');
  });

  test(
    'every Seerah UI string is translated in all 14 other languages',
    () async {
      final keys = _keysInScope().toList()..sort();
      final gaps = <String, List<String>>{};
      for (final lang in others) {
        await CoursePacks.ensure(lang);
        for (final k in keys) {
          final en = t('en', k);
          // The bottom-nav labels are shown through translateSalah.
          final shown = k.startsWith('nav')
              ? translateSalah(lang, t(lang, k))
              : t(lang, k);
          if (_sameByDesign(en)) continue;
          if (_sameWordsOk(lang, k)) continue;
          // Digits are converted to the language's numerals, so compare with
          // the English text converted the same way.
          if (shown == en || shown == localizeNumerals(lang, en)) {
            (gaps[lang] ??= []).add(k);
          }
        }
      }
      final report = gaps.entries
          .map(
            (e) =>
                '${e.key}: ${e.value.length} -> ${e.value.take(25).join(", ")}',
          )
          .join('\n');
      expect(gaps, isEmpty, reason: '\n$report');
    },
  );

  test('placeholders survive translation (no {n} lost or invented)', () async {
    final keys = _keysInScope().toList()..sort();
    final bad = <String>[];
    for (final lang in langs) {
      await CoursePacks.ensure(lang);
      for (final k in keys) {
        final en = _placeholders(t('en', k));
        final tr = _placeholders(t(lang, k));
        if (en.isEmpty && tr.isEmpty) continue;
        if (!(en.length == tr.length && en.containsAll(tr))) {
          bad.add('$lang/$k en=$en tr=$tr');
        }
      }
    }
    expect(bad, isEmpty, reason: bad.join('\n'));
  });

  test('no translated Seerah string is empty or whitespace', () async {
    final keys = _keysInScope().toList()..sort();
    final bad = <String>[];
    for (final lang in langs) {
      await CoursePacks.ensure(lang);
      for (final k in keys) {
        if (t(lang, k).trim().isEmpty) bad.add('$lang/$k');
      }
    }
    expect(bad, isEmpty);
  });

  test('language packs contain no corrupted placeholder / honorific tokens', () {
    // Machine translation once mangled {n}-style placeholders into XPNX-style
    // tokens (and transliterated them) and turned the (ؓ/ؑ) honorific marks into
    // "ХРАДИКС"-style words. None of that may reach a user.
    final bad = RegExp(
      r'XP[A-Z]*X|\bX[A-Z]{3,}X\b|एक्सपी|ایکس\s*پی|এক্সপি|ХРАДИКС|ХАЛАЙХИКС|КСАЛАИХИКС|萨莱希克斯',
    );
    final found = <String>[];
    for (final f in Directory('assets/i18n').listSync().whereType<File>()) {
      if (!f.path.endsWith('.json')) continue;
      final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      for (final sec in const ['ui', 'phrases']) {
        (j[sec] as Map).forEach((k, v) {
          if (bad.hasMatch('$v')) {
            found.add('${f.uri.pathSegments.last}/$sec/$k => $v');
          }
        });
      }
    }
    expect(found, isEmpty, reason: found.take(40).join('\n'));
  });

  test('"part" is never translated as a machine part / piece', () {
    // Parts of the course must read as "parts / sections", not spare parts,
    // pieces or components.
    final forbidden = <String, RegExp>{
      'ru': RegExp('[Зз]апчаст|[Дд]етал[ьеиюя]'),
      'zh': RegExp('零件|部件'),
      'es': RegExp(r'\b[Pp]iezas?\b'),
      'fr': RegExp(r'\b[Pp]ièces?\b'),
      'fa': RegExp('قطعه|قطعات'),
      'ur': RegExp('پرزہ|پرزے'),
      'tr': RegExp('[Pp]arça'),
    };
    final found = <String>[];
    forbidden.forEach((lang, re) {
      final j =
          jsonDecode(File('assets/i18n/$lang.json').readAsStringSync())
              as Map<String, dynamic>;
      (j['ui'] as Map).forEach((k, v) {
        if (re.hasMatch('$v')) found.add('$lang/$k => $v');
      });
    });
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test('wrong-sense words: "share certificate" / "watch" / "scores"', () {
    // "Share Certificate" was translated as a stock/share certificate and
    // "Watch — Part N" as a wristwatch.
    final checks = <String, Map<String, RegExp>>{
      'shareCertificate': {
        'zh': RegExp('股份|股票'),
        'tr': RegExp('[Hh]isse'),
        'es': RegExp('acciones'),
        'de': RegExp('Aktien'),
        'fr': RegExp("actions"),
        'ms': RegExp('Saham'),
      },
      'watchPartN': {
        'zh': RegExp('手表'),
        'ru': RegExp('Часы'),
        'fa': RegExp('ساعت'),
      },
      'seeAllScores': {'de': RegExp('Partitur'), 'fr': RegExp('partitions')},
    };
    final found = <String>[];
    checks.forEach((key, perLang) {
      perLang.forEach((lang, re) {
        final j =
            jsonDecode(File('assets/i18n/$lang.json').readAsStringSync())
                as Map<String, dynamic>;
        final v = '${(j['ui'] as Map)[key]}';
        if (re.hasMatch(v)) found.add('$lang/$key => $v');
      });
    });
    expect(found, isEmpty, reason: found.join('\n'));
  });

  test(
    'billing copy matches the English offer (monthly or one-time lifetime)',
    () {
      // The locked-part screen is neutral ("choose a plan"); translations
      // once claimed "lifetime / one-time payment" only.
      final lifetimeOnly = RegExp(
        'пожизнен|разов|lebenslang|einmalig|de por vida|pago único|终身访问|一次性解锁|आजीवन|एक बार की खरीद',
      );
      final found = <String>[];
      for (final lang in others.where((l) => l != 'ar')) {
        final j =
            jsonDecode(File('assets/i18n/$lang.json').readAsStringSync())
                as Map<String, dynamic>;
        final ui = j['ui'] as Map;
        // unlockFullAccessBodyPlain is the lifetime (one-time) card now; the
        // "lifetime price says one-time" test below covers it.
        for (final k in const ['requiresFullAccessBody']) {
          final v = '${ui[k]}';
          if (lifetimeOnly.hasMatch(v)) found.add('$lang/$k => $v');
        }
      }
      expect(found, isEmpty, reason: found.join('\n'));
    },
  );

  test('100 parts and 8 eras are translated in every language', () async {
    expect(PARTS.length, 100);
    final gaps = <String>[];
    for (final lang in others) {
      await CoursePacks.ensure(lang);
      for (final p in PARTS) {
        final title = p.localizedTitle(lang);
        final sub = p.localizedSubtitle(lang);
        if (title.trim().isEmpty) {
          gaps.add('$lang part ${p.partNumber} title empty');
        }
        if (sub.trim().isEmpty) {
          gaps.add('$lang part ${p.partNumber} subtitle empty');
        }
        if (title == p.title) {
          gaps.add('$lang part ${p.partNumber} title = English');
        }
        if (sub == p.subtitle) {
          gaps.add('$lang part ${p.partNumber} sub = English');
        }
      }
      for (final e in ERAS) {
        if (e.localizedName(lang) == e.name) {
          gaps.add('$lang era ${e.id} = English');
        }
      }
    }
    expect(
      gaps,
      isEmpty,
      reason: '${gaps.length} gaps\n${gaps.take(60).join("\n")}',
    );
  });

  test('reference data is translated in every language', () async {
    final gaps = <String>[];
    void check(String lang, String what, String en, String shown) {
      if (en.isEmpty) return;
      if (!RegExp(r'[A-Za-z]{4,}').hasMatch(en)) return;
      // Personal names and hadith books are written in Latin script as-is in
      // Latin-script languages; Religion / Expedition are the same words.
      if (_latinLangs.contains(lang) &&
          (what == 'wife.name' ||
              what == 'child.mother' ||
              what == 'miracle.source' ||
              en == 'Religion' ||
              en == 'Expedition')) {
        return;
      }
      if (shown == en) {
        gaps.add('$lang $what: "${en.length > 50 ? en.substring(0, 50) : en}"');
      }
    }

    for (final lang in others) {
      await CoursePacks.ensure(lang);
      for (final s in kReferenceSections) {
        check(lang, 'section.title', s.title, s.localizedTitle(lang));
        check(
          lang,
          'section.desc',
          s.description,
          s.localizedDescription(lang),
        );
      }
      for (final w in kWives) {
        check(lang, 'wife.name', w.name, w.localizedName(lang));
        check(lang, 'wife.notes', w.notes, w.localizedNotes(lang));
      }
      for (final c in kChildren) {
        check(lang, 'child.notes', c.notes, c.localizedNotes(lang));
        check(lang, 'child.mother', c.mother, c.localizedMother(lang));
      }
      for (final e in kTimeline) {
        check(lang, 'timeline.title', e.title, e.localizedTitle(lang));
        check(
          lang,
          'timeline.desc',
          e.description,
          e.localizedDescription(lang),
        );
      }
      for (final b in kBattles) {
        check(
          lang,
          'battle.significance',
          b.significance,
          b.localizedSignificance(lang),
        );
        check(lang, 'battle.outcome', b.outcome, b.localizedOutcome(lang));
        check(lang, 'battle.type', b.type, b.localizedType(lang));
      }
      for (final m in kMiracles) {
        check(lang, 'miracle.title', m.title, m.localizedTitle(lang));
        check(
          lang,
          'miracle.desc',
          m.description,
          m.localizedDescription(lang),
        );
        check(lang, 'miracle.source', m.source, m.localizedSource(lang));
      }
      for (final x in kTerms) {
        check(lang, 'term.def', x.definition, x.localizedDefinition(lang));
        check(lang, 'term.cat', x.category, x.localizedCategory(lang));
      }
      for (final p in kKeyPeople) {
        check(lang, 'person.role', p.role, p.localizedRole(lang));
        check(lang, 'person.desc', p.description, p.localizedDescription(lang));
        check(lang, 'person.cat', p.category, p.localizedCategory(lang));
      }
      for (final p in kPlaces) {
        check(lang, 'place.sig', p.significance, p.localizedSignificance(lang));
        check(lang, 'place.cat', p.category, p.localizedCategory(lang));
      }
    }
    expect(
      gaps,
      isEmpty,
      reason: '${gaps.length} gaps\n${gaps.take(80).join("\n")}',
    );
  });

  test(
    'Prophet facts: every fact has a translation in the 12 asset packs',
    () async {
      final en = <String>{};
      // Only the fields ProphetFactsSection actually renders.
      const shownFields = {
        'facts': ['clean_fact', 'category'],
        'miracles': ['fact', 'type'],
        'prophecies': ['fact', 'fulfillment'],
      };
      for (final n in shownFields.keys) {
        final raw = await rootBundle.loadString('assets/facts/$n.json');
        for (final m
            in (jsonDecode(raw) as List).cast<Map<String, dynamic>>()) {
          for (final f in shownFields[n]!) {
            final v = '${m[f] ?? ''}';
            if (v.trim().length > 3) en.add(v);
          }
        }
      }
      en.addAll(const [
        'Did You Know?',
        'Miracles of the Prophet ﷺ',
        'Prophecies of the Prophet ﷺ',
      ]);
      expect(en.length, greaterThan(50));
      final gaps = <String>[];
      for (final lang in others.where((l) => l != 'ar' && l != 'fr')) {
        final raw = await rootBundle.loadString('assets/facts/i18n/$lang.json');
        final map = (jsonDecode(raw) as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v.toString()),
        );
        final missing = <String>[];
        for (final s in en) {
          final hit = map[s];
          if (hit == null || hit.trim().isEmpty || hit == s) {
            // Transliterated terms that stay as-is in Latin-script languages.
            if (_latinLangs.contains(lang) &&
                const {"Da'wah", 'Miʿraj'}.contains(s)) {
              continue;
            }
            missing.add(s);
          }
        }
        if (missing.isNotEmpty) {
          gaps.add('$lang: ${missing.length} of ${en.length}: $missing');
        }
      }
      // The -ar / -fr variants must stay in step with the English list.
      for (final n in shownFields.keys) {
        final base =
            (jsonDecode(await rootBundle.loadString('assets/facts/$n.json'))
                    as List)
                .length;
        for (final s in const ['ar', 'fr']) {
          final len =
              (jsonDecode(
                        await rootBundle.loadString('assets/facts/$n-$s.json'),
                      )
                      as List)
                  .length;
          if (len != base) {
            gaps.add('$n-$s has $len entries, English has $base');
          }
        }
      }
      expect(gaps, isEmpty, reason: gaps.join('\n'));
    },
  );

  test('video fullscreen controls are localized in all 15 languages', () async {
    for (final key in const ['fullscreen', 'exitFullscreen']) {
      final en = t('en', key);
      expect(en, isNot(key), reason: 'English entry for $key');
      for (final lang in others) {
        // Only one language pack is resident at a time.
        await CoursePacks.ensure(lang);
        final v = t(lang, key);
        expect(v, isNot(key), reason: '$lang/$key missing');
        if (!_latinLangs.contains(lang)) {
          expect(v, isNot(en), reason: '$lang/$key still English');
        }
      }
    }
  });

  test('regression: Account billing lines are translated in all 15 languages, '
      'and the two unused offer-contradicting strings are gone', () async {
    // These showed in English in every language except en, ar, fr and id.
    const keys = [
      'faqAPayment',
      'lifetimeAccess',
      'cancelsOn',
      'renewsOn',
      'billedViaPlayStore',
      'billedViaAppStore',
    ];
    for (final key in keys) {
      expect(t('en', key), isNot(key), reason: 'English entry for $key');
    }
    for (final lang in others) {
      await CoursePacks.ensure(lang);
      for (final key in keys) {
        final v = t(lang, key);
        final en = t('en', key);
        expect(v, isNot(key), reason: '$lang/$key missing');
        expect(v, isNot(en), reason: '$lang/$key still English');
        // The date placeholder must survive.
        if (en.contains('{date}')) {
          expect(v, contains('{date}'), reason: '$lang/$key lost {date}');
        }
        // Not a placeholder-only line and not a mixed-in English sentence.
        if (!_latinLangs.contains(lang)) {
          expect(
            RegExp(
              r'\b(Billed|through|subscriptions|Renews|Cancels)\b',
            ).hasMatch(v),
            isFalse,
            reason: '$lang/$key has English words: $v',
          );
        }
      }
    }
    // Strings no screen uses that said "lifetime only" / "one-time" for
    // every plan.
    for (final stale in const [
      'faqMonthlyVsLifetimeA',
      'refundInstantCancel',
    ]) {
      expect(t('en', stale), stale, reason: '$stale should be removed');
    }
  });

  test('the intro tour question and the Account tour row are translated '
      '(the English literals go through the phrase tables)', () {
    const literals = [
      'Watch the tour?',
      "A short look at Salah, Quran, Du'a, and Seerah. It plays by itself.",
      'Watch',
      'Skip',
      'App tour',
      "Salah, Quran, Du'a, and Seerah, with an example in each",
    ];
    for (final lang in others) {
      for (final text in literals) {
        final v = translateSalah(lang, text);
        expect(v, isNot(text), reason: '$lang: "$text" has no translation');
        expect(v.trim(), isNotEmpty, reason: '$lang: "$text"');
      }
    }
  });

  test('regression: the card that shows the LIFETIME price says one-time, '
      'never monthly (15 languages)', () async {
    // unlockFullAccessBody sits next to a single store price. It read the
    // MONTHLY product while 12 languages described a one-time payment, so an
    // Indonesian customer saw the monthly "Rp 18.000" described as "sekali
    // bayar". It now reads the LIFETIME product, and every language must
    // describe a one-time payment (and none a subscription / per month).
    const monthly = <String, List<String>>{
      'en': ['month', 'subscription'],
      'ar': ['شهري', 'شهريًا', 'اشتراك'],
      'fr': ['mois', 'mensuel', 'abonnement'],
      'id': ['bulan', 'langganan'],
      'ms': ['bulan', 'langganan'],
      'zh': ['每月', '月度', '订阅'],
      'ru': ['месяц', 'ежемесячн', 'подписк'],
      'sw': ['mwezi', 'usajili'],
      'es': [' mes', 'mensual', 'suscripci'],
      'de': ['Monat', 'abonnement', 'Abo'],
      'tr': ['ayda', 'aylık', 'abonelik'],
      'hi': ['माह', 'मासिक', 'सदस्यता'],
      'ur': ['ماہانہ', 'سبسکرپشن'],
      'bn': ['মাস', 'মাসিক', 'সাবস্ক্রিপশন'],
      'fa': ['ماه', 'اشتراک'],
    };
    const oneTime = <String, List<String>>{
      'en': ['one time', 'one-time'],
      'ar': ['مرة واحدة', 'دفعة واحدة'],
      'fr': ['en une fois', 'paiement unique'],
      'id': ['sekali bayar'],
      'ms': ['sekali bayar', 'sekali sahaja'],
      'zh': ['一次性'],
      'ru': ['разов'],
      'sw': ['mara moja'],
      'es': ['un solo pago'],
      'de': ['einmalig', 'Einmalzahlung'],
      'tr': ['tek seferde', 'tek seferlik'],
      'hi': ['एक बार'],
      'ur': ['ایک بار'],
      'bn': ['এক-বার', 'একবারের'],
      'fa': ['یک پرداخت'],
    };
    for (final lang in kCourseLangOptions.map((o) => o.code)) {
      await CoursePacks.ensure(lang);
      final body = t(lang, 'unlockFullAccessBody');
      final plain = t(lang, 'unlockFullAccessBodyPlain');
      expect(body, contains('{price}'), reason: '$lang lost {price}');
      for (final text in [body, plain]) {
        expect(
          oneTime[lang]!.any(text.contains),
          isTrue,
          reason: '$lang must describe a one-time payment: $text',
        );
        for (final w in monthly[lang]!) {
          expect(
            text.contains(w),
            isFalse,
            reason: '$lang says "$w" beside the lifetime price: $text',
          );
        }
      }
      // The locked-part screen shows no price and the paywall sells both
      // plans, so it must not claim a monthly subscription is required.
      final locked = t(lang, 'requiresFullAccessBody');
      for (final w in monthly[lang]!) {
        expect(
          locked.contains(w),
          isFalse,
          reason: '$lang requiresFullAccessBody says "$w": $locked',
        );
      }
      // And the lifetime FAQ answer must not read as a per-month price.
      final faq = t(lang, 'faqIsSubscriptionA');
      for (final w in monthly[lang]!) {
        if (w == 'subscription' || w == 'abonnement') continue;
        expect(
          faq.contains(w),
          isFalse,
          reason: '$lang faqIsSubscriptionA reads as monthly ("$w"): $faq',
        );
      }
    }
  });

  test(
    'regression: plan names are real words, not literal renderings',
    () async {
      const bad = <String, List<String>>{
        'de': ['Lebensdauer'],
        'es': ['Vida'],
        'fr': ['Durée de vie'],
        'ru': ['Продолжительность жизни'],
        'zh': ['寿命'],
        'fa': ['طول عمر'],
        'hi': ['महीने के'],
      };
      for (final e in bad.entries) {
        await CoursePacks.ensure(e.key);
        final all = [t(e.key, 'planLifetime'), t(e.key, 'planMonthly')];
        for (final w in e.value) {
          expect(all, isNot(contains(w)), reason: '${e.key} plan name "$w"');
        }
      }
    },
  );

  test(
    'regression: copy that says "one time" is fed the lifetime store price',
    () {
      // Every use of unlockFullAccessBody must pass the LIFETIME product's
      // price, never the monthly one.
      final uses = <String>[];
      for (final f
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))) {
        final src = f.readAsStringSync();
        if (!src.contains("'unlockFullAccessBody'") ||
            f.path.endsWith('app_strings.dart')) {
          continue;
        }
        uses.add(f.path);
        expect(
          src.contains('iapLifetimeIndividual'),
          isTrue,
          reason:
              '${f.path} shows the one-time copy but not the lifetime price',
        );
        expect(
          src.contains('iapMonthlyIndividual'),
          isFalse,
          reason: '${f.path} must not feed the monthly price to one-time copy',
        );
      }
      // No screen shows this copy today (the old "continue" card that did was
      // dead code and is removed). The guard stays so that anyone who brings
      // it back has to feed it the lifetime price.
      expect(uses, isA<List<String>>());
    },
  );

  test('regression: Prophet-facts source names are not English in non-Latin '
      'languages', () {
    final src = File(
      'lib/features/course/widgets/prophet_facts_section.dart',
    ).readAsStringSync();
    for (final lang in const ['ar', 'fa', 'ur', 'ru', 'zh', 'hi', 'bn']) {
      expect(
        src.contains("'$lang':") || src.contains('"$lang":'),
        isTrue,
        reason: 'no _refNames entry for $lang',
      );
    }
  });

  test('regression: no caching of theme colours in statics', () {
    // The Read tab once built its markdown style sheet once ("static final"),
    // so it kept the old theme's colours after a theme switch.
    final src = File(
      'lib/features/course/widgets/read_tab.dart',
    ).readAsStringSync();
    expect(src.contains('static final MarkdownStyleSheet'), isFalse);
    expect(src.contains('Object.hash('), isTrue);
  });
}
