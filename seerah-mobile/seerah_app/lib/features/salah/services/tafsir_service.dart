import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import 'tafsir_translator.dart';

/// One Sunni Salafi commentary the reader can open for a single ayah.
///
/// [slug] is the dataset folder when that language has the work itself.
/// When it is null, the English edition is translated on the device.
class TafsirEdition {
  final String id;
  final String labelKey;

  /// Dataset folder. Null when this language reads a translation of the
  /// English edition.
  final String? slug;
  final String englishSlug;

  /// Ibn Kathir and As-Sa'di explain a passage, so nearby ayahs share one
  /// text. Al-Mukhtasar and Al-Muyassar explain one ayah at a time.
  final bool passage;

  const TafsirEdition({
    required this.id,
    required this.labelKey,
    required this.slug,
    required this.englishSlug,
    required this.passage,
  });
}

/// Salafi commentaries available for [lang]. Ibn Kathir comes first.
///
/// Only works that exist as a real edition, or that can be translated from
/// an English Salafi edition, are listed. German, Malay, and Swahili have
/// no published edition here, so they read Ibn Kathir and Al-Mukhtasar
/// translated from English.
List<TafsirEdition> tafsirEditionsFor(String lang) {
  const ibnEn = 'en-tafisr-ibn-kathir';
  const mukhEn = 'en-tafsir-al-mukhtasar';
  const ibnSlug = {
    'en': ibnEn,
    'ar': 'ar-tafsir-ibn-kathir',
    'ur': 'ur-tafseer-ibn-e-kaseer',
    'ru': 'ru-tafsir-ibne-kahtir',
    'tr': 'tr-tafsir-ibne-kathir',
    'bn': 'bn-tafseer-ibn-e-kaseer',
  };
  const mukhSlug = {
    'en': mukhEn,
    'ar': 'ar-tafsir-al-mukhtasar',
    'fr': 'french-mokhtasar',
    'es': 'spanish-mokhtasar',
    'fa': 'persian-mokhtasar',
    'id': 'indonesian-mokhtasar',
    'hi': 'hindi-mokhtasar',
    'zh': 'chinese-mokhtasar',
    'ru': 'russian-mokhtasar',
    'tr': 'turkish-mokhtasar',
    'bn': 'bengali-mokhtasar',
  };
  const saadiSlug = {
    'ar': 'ar-tafsir-as-saadi',
    'ur': 'ur-tafsir-as-saadi-urdu',
    'ru': 'tafsir-as-saadi-russian',
    'id': 'id-tafsir-as-saadi',
    'tr': 'turkish-tafsir-as-saadi-turkish',
  };

  TafsirEdition edition({
    required String id,
    required String labelKey,
    required String? slug,
    required String englishSlug,
    required bool passage,
  }) {
    return TafsirEdition(
      id: id,
      labelKey: labelKey,
      slug: slug,
      englishSlug: englishSlug,
      passage: passage,
    );
  }

  // Ibn Kathir opens first. Al-Mukhtasar and Al-Muyassar are written for
  // one ayah. As-Sa'di and Ibn Uthaymeen explain a passage, and name the
  // ayahs they cover.
  return [
    edition(
      id: 'ibnKathir',
      labelKey: 'tafsirIbnKathir',
      slug: ibnSlug[lang],
      englishSlug: ibnEn,
      passage: true,
    ),
    edition(
      id: 'mukhtasar',
      labelKey: 'tafsirMukhtasar',
      slug: mukhSlug[lang],
      englishSlug: mukhEn,
      passage: false,
    ),
    if (saadiSlug[lang] != null)
      edition(
        id: 'saadi',
        labelKey: 'tafsirSaadi',
        slug: saadiSlug[lang],
        englishSlug: '',
        passage: true,
      ),
    if (lang == 'ar')
      edition(
        id: 'muyassar',
        labelKey: 'tafsirMuyassar',
        slug: 'ar-tafsir-muyassar',
        englishSlug: '',
        passage: false,
      ),
    if (lang == 'ar')
      edition(
        id: 'uthaymeen',
        labelKey: 'tafsirUthaymeen',
        slug: 'tafsir-ibn-uthaymeen',
        englishSlug: '',
        passage: true,
      ),
  ];
}

/// Provides per-verse tafsir (commentary).
///
/// Ibn Kathir opens first. As-Sa'di and Ibn Uthaymeen explain a passage, so
/// they say which ayahs they cover. A language with no edition of a work
/// reads the English text translated on the device.
class TafsirService {
  TafsirService._();

  static final TafsirService instance = TafsirService._();

  /// Pinned to an exact commit of the dataset (not `@main`) so upstream
  /// edits/renames can never change or break what users see without an app
  /// update. Bump deliberately after checking the new commit.
  static const _datasetBase =
      'https://cdn.jsdelivr.net/gh/spa5k/tafsir_api@311a038bf532fa84566ca1bb2cdbeb210da3d5ed/tafsir';

  final Map<String, String> _memory = {};

  /// True when opening tafsir in [lang] has to translate an English edition
  /// on the device. German, Malay, and Swahili always do. Others do for any
  /// work they do not have natively, such as French Ibn Kathir.
  static bool needsOnDeviceTranslation(String lang) =>
      tafsirEditionsFor(lang).any((edition) => edition.slug == null);

  /// The commentary shown first for this ayah, in [lang].
  Future<String?> getTafsir(int surah, int verse, [String lang = 'en']) {
    return loadEdition(tafsirEditionsFor(lang).first, surah, verse, lang);
  }

  /// The ayahs a passage commentary covers together, found by which
  /// neighbours return the identical text. Null when it is one ayah, when
  /// the text could not be loaded, or when the passage runs too long to
  /// name.
  Future<({int from, int to})?> passageRange(
    TafsirEdition edition,
    int surah,
    int verse,
    int total,
  ) async {
    if (!edition.passage) return null;
    final slug = edition.slug ?? edition.englishSlug;
    if (slug.isEmpty) return null;
    final here = await _fetchSlug(slug, surah, verse);
    if (here == null) return null;
    const cap = 40;
    var from = verse;
    while (from > 1) {
      if (verse - from >= cap) return null;
      if (await _fetchSlug(slug, surah, from - 1) != here) break;
      from--;
    }
    var to = verse;
    while (to < total) {
      if (to - verse >= cap) return null;
      if (await _fetchSlug(slug, surah, to + 1) != here) break;
      to++;
    }
    return from == to ? null : (from: from, to: to);
  }

  /// One chosen commentary for this ayah.
  Future<String?> loadEdition(
    TafsirEdition edition,
    int surah,
    int verse,
    String lang,
  ) async {
    final slug = edition.slug;
    if (slug != null) {
      return _fetchSlug(slug, surah, verse);
    }
    final english = await _fetchSlug(edition.englishSlug, surah, verse);
    if (english == null || lang == 'en') return english;
    return TafsirTranslator.instance.translate(
      english,
      lang,
      cacheFile: await _cacheFile(surah, verse, 'tr_${lang}_${edition.id}_'),
    );
  }

  Future<String?> _fetchSlug(String slug, int surah, int verse) async {
    final memoryKey = '$slug:$surah:$verse';
    final memory = _memory[memoryKey];
    if (memory != null) return memory;
    try {
      final cache = await _cacheFile(surah, verse, 'ed_${slug}_');
      if (await cache.exists()) {
        final text = (await cache.readAsString()).trim();
        if (text.isNotEmpty) return _memory[memoryKey] = text;
      }
      final response = await http
          .get(Uri.parse('$_datasetBase/$slug/$surah/$verse.json'))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final text = _stripHtml((decoded['text'] as String? ?? '').trim());
        if (text.isNotEmpty) {
          try {
            await cache.writeAsString(text);
          } catch (_) {}
          return _memory[memoryKey] = text;
        }
      }
    } catch (_) {}
    return null;
  }

  Future<File> _cacheFile(int surah, int verse, [String prefix = '']) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/tafsir_cache');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return File('${dir.path}/$prefix${surah}_$verse.txt');
  }

  String _stripHtml(String html) => html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'<[^>]+>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}
