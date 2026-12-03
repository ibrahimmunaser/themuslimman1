import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../iman_heart/iman_heart_service.dart';
import '../data/tasbeeh_dhikr.dart';

const _kTasbeehKey = 'tasbeeh_counter_v1';

/// Largest goal the counter accepts.
const kTasbeehMaxGoal = 9999;

/// What happened on a tap, so the screen can pick the right animation.
enum TasbeehTap { counted, completed }

/// The counter's saved state. Each dhikr keeps its own count, goal, and
/// completed rounds, so switching dhikr and coming back keeps your place.
class TasbeehState {
  final bool loaded;
  final String dhikrId;
  final Map<String, int> counts;

  /// Chosen goal per dhikr. 0 means count with no limit.
  final Map<String, int> goals;
  final Map<String, int> rounds;

  const TasbeehState({
    this.loaded = false,
    required this.dhikrId,
    this.counts = const {},
    this.goals = const {},
    this.rounds = const {},
  });

  int countFor(String id) => counts[id] ?? 0;
  int roundsFor(String id) => rounds[id] ?? 0;

  int goalFor(String id) {
    final chosen = goals[id];
    if (chosen != null) return chosen;
    return tasbeehDhikrById(id).repetitions ?? kTasbeehDefaultGoal;
  }

  int get count => countFor(dhikrId);
  int get goal => goalFor(dhikrId);
  int get completedRounds => roundsFor(dhikrId);
  bool get isComplete => goal > 0 && count >= goal;

  TasbeehState copyWith({
    bool? loaded,
    String? dhikrId,
    Map<String, int>? counts,
    Map<String, int>? goals,
    Map<String, int>? rounds,
  }) => TasbeehState(
    loaded: loaded ?? this.loaded,
    dhikrId: dhikrId ?? this.dhikrId,
    counts: counts ?? this.counts,
    goals: goals ?? this.goals,
    rounds: rounds ?? this.rounds,
  );

  Map<String, dynamic> toJson() => {
    'dhikrId': dhikrId,
    'counts': counts,
    'goals': goals,
    'rounds': rounds,
  };

  static Map<String, int> _ints(Object? raw) {
    if (raw is! Map) return const {};
    return {
      for (final item in raw.entries)
        if (item.value is num && (item.value as num) >= 0)
          '${item.key}': (item.value as num).toInt(),
    };
  }

  factory TasbeehState.fromJson(Map<String, dynamic> json) => TasbeehState(
    loaded: true,
    dhikrId: tasbeehDhikrById(json['dhikrId'] as String?).id,
    counts: _ints(json['counts']),
    goals: _ints(json['goals']),
    rounds: _ints(json['rounds']),
  );
}

class TasbeehNotifier extends StateNotifier<TasbeehState> {
  TasbeehNotifier() : super(TasbeehState(dhikrId: kTasbeehDhikr.first.id)) {
    _load();
  }

  Future<void> _load() async {
    var next = state.copyWith(loaded: true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kTasbeehKey);
      if (raw != null) {
        next = TasbeehState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      // Unreadable saved data starts a fresh count.
    }
    if (mounted) state = next;
  }

  void _set(TasbeehState next) {
    state = next;
    _save(next);
  }

  Future<void> _save(TasbeehState value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kTasbeehKey, jsonEncode(value.toJson()));
    } catch (_) {
      // The count stays in memory for this visit.
    }
  }

  /// Counts one. A tap after the goal is reached begins the next round.
  TasbeehTap tap() {
    final id = state.dhikrId;
    final goal = state.goal;
    final next = state.isComplete ? 1 : state.count + 1;
    final completed = goal > 0 && next >= goal;
    _set(
      state.copyWith(
        counts: {...state.counts, id: next},
        rounds: completed
            ? {...state.rounds, id: state.completedRounds + 1}
            : null,
      ),
    );
    if (_isHeartRound(goal, next)) ImanHeartService.instance.addTasbeehRound();
    return completed ? TasbeehTap.completed : TasbeehTap.counted;
  }

  /// Whether reaching [count] finishes a round the iman heart counts: a
  /// goal of 33 or more reached, or every 33rd count with no limit.
  static bool _isHeartRound(int goal, int count) {
    const size = ImanHeartRules.tasbeehRoundSize;
    if (count <= 0) return false;
    if (goal == 0) return count % size == 0;
    return goal >= size && count >= goal;
  }

  /// Takes back the last count.
  void undo() {
    if (state.count <= 0) return;
    final id = state.dhikrId;
    final wasComplete = state.isComplete;
    if (_isHeartRound(state.goal, state.count)) {
      ImanHeartService.instance.removeTasbeehRound();
    }
    _set(
      state.copyWith(
        counts: {...state.counts, id: state.count - 1},
        rounds: wasComplete && state.completedRounds > 0
            ? {...state.rounds, id: state.completedRounds - 1}
            : null,
      ),
    );
  }

  /// Sets this dhikr's count and rounds back to zero.
  void reset() {
    final id = state.dhikrId;
    _set(
      state.copyWith(
        counts: {...state.counts, id: 0},
        rounds: {...state.rounds, id: 0},
      ),
    );
  }

  void select(String dhikrId) {
    final id = tasbeehDhikrById(dhikrId).id;
    if (id == state.dhikrId) return;
    _set(state.copyWith(dhikrId: id));
  }

  /// Sets how many times to say the current dhikr. 0 is no limit. A
  /// count already past the new goal starts again from zero.
  void setGoal(int goal) {
    final id = state.dhikrId;
    final value = goal.clamp(0, kTasbeehMaxGoal);
    final keepCount = value == 0 || state.count < value;
    _set(
      state.copyWith(
        goals: {...state.goals, id: value},
        counts: keepCount ? null : {...state.counts, id: 0},
      ),
    );
  }
}

final tasbeehProvider = StateNotifierProvider<TasbeehNotifier, TasbeehState>(
  (ref) => TasbeehNotifier(),
);
