import 'package:seerah_app/l10n/salah_phrases.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../l10n/course_langs.dart';
import '../../l10n/course_packs.dart';
import '../../features/salah/services/tafsir_service.dart';
import '../../features/salah/services/tafsir_translator.dart';
import '../models/part_model.dart';
import '../network/api_client.dart';

export '../../l10n/course_langs.dart'
    show
        courseLangQuery,
        kSupportedCourseLangs,
        isRtlCourseLang,
        courseLangLabel,
        courseLangFlag,
        kCourseLangOptions;

// ─── Course language preference ───────────────────────────────────────────────
// Persisted to SharedPreferences. When changed, all lang-sensitive providers
// automatically re-fetch because they watch this provider.

const _courseLangKey = 'seerah_course_lang';

/// Public alias of [_courseLangKey] for code outside this file that needs
/// to read/clear the persisted language pref directly (e.g. [CrashGuard]'s
/// last-resort recovery, which runs before any provider exists).
const courseLangPrefsKey = _courseLangKey;

/// Loads the persisted course language straight into the [salahLang] global,
/// independent of [CourseLangNotifier]'s own (lazy, Riverpod-provider-gated)
/// lifecycle. Call this and await it before any eager startup work that
/// schedules Salah notifications (see main.dart's `initState`) — those bake
/// their title/body text in at schedule time using the [salahLang] global
/// (no BuildContext exists there), so scheduling before this completes
/// silently bakes in the wrong language (the 'en' default) until the next
/// reschedule, with no user-visible sign anything is wrong until a
/// notification actually fires.
Future<void> loadSalahLangFromPrefs() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_courseLangKey);
  if (saved != null && kSupportedCourseLangs.contains(saved)) {
    salahLang = saved;
  }
}

class CourseLangNotifier extends StateNotifier<String> {
  CourseLangNotifier() : super('en') {
    _load();
  }

  /// Fixed language, no persistence/loading (used by the App Guard engine).
  CourseLangNotifier.fixed(super.lang);

  void setFixed(String lang) {
    if (lang == state) return;
    state = lang;
    salahLang = lang;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_courseLangKey);
    if (saved != null &&
        kSupportedCourseLangs.contains(saved) &&
        state != saved) {
      await CoursePacks.ensure(saved);
      state = saved;
      salahLang = saved;
      _prewarmTafsirModels(saved);
    }
  }

  Future<void> setLang(String lang) async {
    if (!kSupportedCourseLangs.contains(lang) || lang == state) return;
    await CoursePacks.ensure(lang);
    state = lang;
    salahLang = lang;
    _prewarmTafsirModels(lang);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_courseLangKey, lang);
  }

  /// For a language that still has to translate an English tafsir (German,
  /// Malay, and Swahili for every work, and others for a work they do not
  /// publish), kick off the on-device translation models' download now,
  /// rather than leaving it to happen the first time the user actually taps
  /// "Tafsir" on a verse. Fire-and-forget: never blocks the language
  /// switch, and failures just mean translation falls back to downloading
  /// on demand as before.
  void _prewarmTafsirModels(String lang) {
    if (TafsirService.needsOnDeviceTranslation(lang)) {
      TafsirTranslator.instance.prewarmModels(lang);
    }
  }
}

final courseLangProvider = StateNotifierProvider<CourseLangNotifier, String>(
  (ref) => CourseLangNotifier(),
);

// Slide image file (medium + thumb URLs)
class SlideFile {
  final String medium;
  final String thumb;
  const SlideFile({required this.medium, required this.thumb});

  factory SlideFile.fromJson(Map<String, dynamic> json) => SlideFile(
    medium: json['medium'] as String? ?? '',
    thumb: json['thumb'] as String? ?? '',
  );
}

class SlideSet {
  final List<SlideFile> presented;
  final List<SlideFile> detailed;
  final List<SlideFile> facts;
  const SlideSet({
    required this.presented,
    required this.detailed,
    required this.facts,
  });
}

final slidesProvider = FutureProvider.family<SlideSet, int>((
  ref,
  partNumber,
) async {
  final lang = ref.watch(courseLangProvider);
  final partId = 'part-$partNumber';
  final response = await ApiClient.instance.dio.get(
    '/api/slides/$partId${courseLangQuery(lang)}',
  );
  final data = response.data as Map<String, dynamic>;

  List<SlideFile> parseList(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((e) => SlideFile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  return SlideSet(
    presented: parseList(data['presented']),
    detailed: parseList(data['detailed']),
    facts: parseList(data['facts']),
  );
});

// Fetches briefing/study guide text for a part
final partContentProvider = FutureProvider.family<PartContent, int>((
  ref,
  partNumber,
) async {
  final lang = ref.watch(courseLangProvider);
  final response = await ApiClient.instance.dio.get(
    '/api/part/$partNumber/content${courseLangQuery(lang)}',
  );
  return PartContent.fromJson(response.data as Map<String, dynamic>);
});

// All three flashcard decks for a part.
class FlashcardSet {
  final List<FlashcardModel> easy;
  final List<FlashcardModel> medium;
  final List<FlashcardModel> full;
  const FlashcardSet({
    required this.easy,
    required this.medium,
    required this.full,
  });

  List<FlashcardModel> forLevel(FlashcardLevel level) {
    switch (level) {
      case FlashcardLevel.easy:
        return easy.isNotEmpty
            ? easy
            : medium.isNotEmpty
            ? medium
            : full;
      case FlashcardLevel.medium:
        return medium.isNotEmpty
            ? medium
            : easy.isNotEmpty
            ? easy
            : full;
      case FlashcardLevel.hard:
        return full.isNotEmpty
            ? full
            : medium.isNotEmpty
            ? medium
            : easy;
    }
  }
}

enum FlashcardLevel { easy, medium, hard }

final flashcardSetProvider = FutureProvider.family<FlashcardSet, int>((
  ref,
  partNumber,
) async {
  final lang = ref.watch(courseLangProvider);
  final partId = 'part-$partNumber';
  final response = await ApiClient.instance.dio.get(
    '/api/flashcards/$partId${courseLangQuery(lang)}',
  );
  final data = response.data;

  List<FlashcardModel> parseList(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((c) => FlashcardModel.fromJson(c as Map<String, dynamic>))
        .toList();
  }

  if (data is List) {
    final cards = parseList(data);
    return FlashcardSet(easy: cards, medium: cards, full: cards);
  }
  if (data is Map) {
    return FlashcardSet(
      easy: parseList(data['easy']),
      medium: parseList(data['medium']),
      full: parseList(data['full']),
    );
  }
  return const FlashcardSet(easy: [], medium: [], full: []);
});

// Legacy single-deck provider kept for backward compat.
final flashcardsProvider = FutureProvider.family<List<FlashcardModel>, int>((
  ref,
  partNumber,
) async {
  final set = await ref.watch(flashcardSetProvider(partNumber).future);
  return set.forLevel(FlashcardLevel.medium);
});

// Fetches quiz questions for a part
final quizProvider = FutureProvider.family<List<QuizQuestion>, int>((
  ref,
  partNumber,
) async {
  final lang = ref.watch(courseLangProvider);
  final partId = 'part-$partNumber';
  final response = await ApiClient.instance.dio.get(
    '/api/quiz/$partId${courseLangQuery(lang)}',
  );
  final data = response.data;

  List<dynamic> questions = [];
  if (data is List) {
    questions = data;
  } else if (data is Map) {
    questions = (data['questions'] ?? []) as List;
  }
  return questions
      .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
      .toList();
});

// Gets all signed asset URLs for a part (video, audio, mindmap, thumbnail).
// Uses the /api/part/{n}/assets endpoint — the single production source of truth.
class PartAssets {
  final String? videoUrl;
  final String? audioUrl;
  final String? mindmapUrl;
  final String? thumbnailUrl;
  const PartAssets({
    this.videoUrl,
    this.audioUrl,
    this.mindmapUrl,
    this.thumbnailUrl,
  });
}

final partAssetsProvider = FutureProvider.family<PartAssets, int>((
  ref,
  partNumber,
) async {
  final lang = ref.watch(courseLangProvider);
  final response = await ApiClient.instance.dio.get(
    '/api/part/$partNumber/assets${courseLangQuery(lang)}',
  );
  final data = response.data as Map<String, dynamic>;
  return PartAssets(
    videoUrl: data['videoUrl'] as String?,
    audioUrl: data['audioUrl'] as String?,
    mindmapUrl: data['mindmapUrl'] as String?,
    thumbnailUrl: data['thumbnailUrl'] as String?,
  );
});

// Infographic image URLs (concise, standard, bento grid) from dedicated API.
class InfographicSet {
  final String? concise;
  final String? standard;
  final String? bentoGrid;

  const InfographicSet({this.concise, this.standard, this.bentoGrid});

  bool get hasAny =>
      (concise?.isNotEmpty ?? false) ||
      (standard?.isNotEmpty ?? false) ||
      (bentoGrid?.isNotEmpty ?? false);
}

final infographicsProvider = FutureProvider.family<InfographicSet, int>((
  ref,
  partNumber,
) async {
  final lang = ref.watch(courseLangProvider);
  final response = await ApiClient.instance.dio.get(
    '/api/infographics/$partNumber${courseLangQuery(lang)}',
  );
  final data = response.data as Map<String, dynamic>;
  return InfographicSet(
    concise: data['concise'] as String?,
    standard: data['standard'] as String?,
    bentoGrid: data['bentoGrid'] as String?,
  );
});
