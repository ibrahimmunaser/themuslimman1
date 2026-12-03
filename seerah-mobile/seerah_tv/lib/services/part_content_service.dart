import 'dart:convert';

import 'package:http/http.dart' as http;

import 'part_assets_service.dart' show PartAccessDeniedException;
import 'tv_session_service.dart';

/// Fetches the real slides/infographics/notes/flashcards/quiz content for a
/// part, straight from production — the same API routes seerah_app's
/// part_provider.dart hits (slidesProvider, infographicsProvider,
/// partContentProvider, flashcardSetProvider, quizProvider), called here
/// with plain http instead of Riverpod/Dio since this TV scaffold has no
/// provider setup yet. See part_assets_service.dart for why Part 15 is the
/// only part that never requires the Cookie header below.
class PartContentService {
  static const _baseUrl = 'https://themuslimman.com';

  static Future<dynamic> _getJson(String path) async {
    final cookie = TvSessionService.cookieHeader;
    final response = await http.get(
      Uri.parse('$_baseUrl$path'),
      headers: cookie == null ? null : {'Cookie': cookie},
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw PartAccessDeniedException(response.statusCode);
    }
    if (response.statusCode != 200) {
      throw Exception('Request failed (${response.statusCode})');
    }
    return jsonDecode(response.body);
  }

  static Future<SlideSet> fetchSlides(
    int partNumber, {
    String lang = 'en',
  }) async {
    final data =
        await _getJson('/api/slides/part-$partNumber?lang=$lang')
            as Map<String, dynamic>;
    return SlideSet(
      presented: _parseSlideList(data['presented']),
      detailed: _parseSlideList(data['detailed']),
      facts: _parseSlideList(data['facts']),
    );
  }

  static List<SlideFile> _parseSlideList(dynamic raw) {
    if (raw is! List) return [];
    return raw
        .map((e) => SlideFile.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<InfographicSet> fetchInfographics(
    int partNumber, {
    String lang = 'en',
  }) async {
    final data =
        await _getJson('/api/infographics/$partNumber?lang=$lang')
            as Map<String, dynamic>;
    return InfographicSet(
      concise: data['concise'] as String?,
      standard: data['standard'] as String?,
      bentoGrid: data['bentoGrid'] as String?,
    );
  }

  static Future<PartContent> fetchContent(
    int partNumber, {
    String lang = 'en',
  }) async {
    final data =
        await _getJson('/api/part/$partNumber/content?lang=$lang')
            as Map<String, dynamic>;
    return PartContent.fromJson(data);
  }

  static Future<List<FlashcardModel>> fetchFlashcards(
    int partNumber, {
    String lang = 'en',
  }) async {
    final data = await _getJson('/api/flashcards/part-$partNumber?lang=$lang');
    List<FlashcardModel> parseList(dynamic raw) {
      if (raw is! List) return [];
      return raw
          .map((e) => FlashcardModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    if (data is List) return parseList(data);
    if (data is Map) {
      // Prefer the medium deck; fall back to whichever deck is non-empty.
      final medium = parseList(data['medium']);
      if (medium.isNotEmpty) return medium;
      final easy = parseList(data['easy']);
      if (easy.isNotEmpty) return easy;
      return parseList(data['full']);
    }
    return const [];
  }

  static Future<List<QuizQuestion>> fetchQuiz(
    int partNumber, {
    String lang = 'en',
  }) async {
    final data = await _getJson('/api/quiz/part-$partNumber?lang=$lang');
    List<dynamic> questions = [];
    if (data is List) {
      questions = data;
    } else if (data is Map) {
      questions = (data['questions'] ?? []) as List;
    }
    return questions
        .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
        .toList();
  }
}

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

  /// Named (label, deck) pairs, in the same priority order seerah_app's
  /// SlidesTab falls back through, filtered to non-empty decks only.
  List<({String label, List<SlideFile> slides})> get nonEmptyDecks => [
    if (presented.isNotEmpty) (label: 'Presented', slides: presented),
    if (detailed.isNotEmpty) (label: 'Detailed', slides: detailed),
    if (facts.isNotEmpty) (label: 'Key Facts', slides: facts),
  ];
}

class InfographicSet {
  final String? concise;
  final String? standard;
  final String? bentoGrid;
  const InfographicSet({this.concise, this.standard, this.bentoGrid});

  List<({String label, String url})> get nonEmptyStyles => [
    if (standard?.isNotEmpty == true) (label: 'Standard', url: standard!),
    if (concise?.isNotEmpty == true) (label: 'Concise', url: concise!),
    if (bentoGrid?.isNotEmpty == true) (label: 'Bento Grid', url: bentoGrid!),
  ];
}

class PartContent {
  final String? briefingText;
  final String? statementOfFactsText;
  const PartContent({this.briefingText, this.statementOfFactsText});

  factory PartContent.fromJson(Map<String, dynamic> json) => PartContent(
    briefingText: json['briefingText'] as String?,
    statementOfFactsText: json['statementOfFactsText'] as String?,
  );
}

class FlashcardModel {
  final String question;
  final String answer;
  const FlashcardModel({required this.question, required this.answer});

  factory FlashcardModel.fromJson(Map<String, dynamic> json) => FlashcardModel(
    question:
        json['side1'] as String? ??
        json['question'] as String? ??
        json['front'] as String? ??
        '',
    answer:
        json['side2'] as String? ??
        json['answer'] as String? ??
        json['back'] as String? ??
        '',
  );
}

class QuizQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? explanation;
  const QuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    this.explanation,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) => QuizQuestion(
    id: json['id'] as String? ?? '',
    question: json['question'] as String? ?? '',
    options: (json['options'] as List?)?.cast<String>() ?? const [],
    correctIndex: json['correctIndex'] as int? ?? 0,
    explanation: json['explanation'] as String?,
  );
}
