import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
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

  /// Goes up on every change, including a tap on the home-screen widget.
  /// The higher one wins when the app and the widget both have a copy.
  final int rev;
  final Map<String, int> counts;

  /// Chosen goal per dhikr. 0 means count with no limit.
  final Map<String, int> goals;
  final Map<String, int> rounds;

  const TasbeehState({
    this.loaded = false,
    required this.dhikrId,
    this.rev = 0,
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
    int? rev,
    Map<String, int>? counts,
    Map<String, int>? goals,
    Map<String, int>? rounds,
  }) => TasbeehState(
    loaded: loaded ?? this.loaded,
    dhikrId: dhikrId ?? this.dhikrId,
    rev: rev ?? this.rev,
    counts: counts ?? this.counts,
    goals: goals ?? this.goals,
    rounds: rounds ?? this.rounds,
  );

  Map<String, dynamic> toJson() => {
    'rev': rev,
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
    rev: json['rev'] is num ? (json['rev'] as num).toInt() : 0,
    dhikrId: tasbeehDhikrById(json['dhikrId'] as String?).id,
    counts: _ints(json['counts']),
    goals: _ints(json['goals']),
    rounds: _ints(json['rounds']),
  );
}

/// A count past its goal is a finished round, not a number to keep showing.
/// Moves on to the next dhikr that still has room. If every one is finished,
/// the next one starts again at zero.
TasbeehState repairTasbeeh(TasbeehState state) {
  final order = [for (final entry in kTasbeehDhikr) entry.id];
  if (order.isEmpty) return state;
  final counts = Map<String, int>.from(state.counts);
  final rounds = Map<String, int>.from(state.rounds);
  var id = order.contains(state.dhikrId) ? state.dhikrId : order.first;
  final origin = id;
  for (var hop = 0; hop < order.length; hop++) {
    final goal = state.goalFor(id);
    var count = counts[id] ?? 0;
    if (goal > 0 && count > goal) {
      counts[id] = goal;
      count = goal;
      if ((rounds[id] ?? 0) < 1) rounds[id] = 1;
    }
    if (goal <= 0 || count < goal) {
      return state.copyWith(dhikrId: id, counts: counts, rounds: rounds);
    }
    id = nextTasbeehId(id);
  }
  final fresh = nextTasbeehId(origin);
  counts[fresh] = 0;
  return state.copyWith(dhikrId: fresh, counts: counts, rounds: rounds);
}

class TasbeehNotifier extends StateNotifier<TasbeehState> {
  TasbeehNotifier() : super(TasbeehState(dhikrId: kTasbeehDhikr.first.id)) {
    _ready = _load();
  }

  /// Finishes when the saved count has been read, so a newer count from the
  /// widget is never overwritten by loading an older saved one afterward.
  late final Future<void> _ready;

  /// The app registers this so a count also refreshes the home-screen widget.
  static void Function()? afterSave;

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
    if (!mounted) return;
    state = repairTasbeeh(next);
    await _takeWidgetCount();
  }

  /// Takes a newer count written by a tap on the widget itself.
  Future<void> reloadFromWidget() async {
    await _ready;
    await _takeWidgetCount();
  }

  Future<void> _takeWidgetCount() async {
    if (kIsWeb || !(Platform.isAndroid || Platform.isIOS)) return;
    try {
      if (Platform.isIOS) {
        await HomeWidget.setAppGroupId('group.com.themuslimman.seerah');
      }
      final raw = await HomeWidget.getWidgetData<String>('hw_tasbeeh_state');
      if (raw == null || raw.isEmpty || !mounted) return;
      final incoming = TasbeehState.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      if (incoming.rev <= state.rev) return;
      final repaired = repairTasbeeh(incoming);
      _countNewRounds(state, repaired);
      state = repaired.copyWith(loaded: true);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kTasbeehKey, jsonEncode(state.toJson()));
    } catch (_) {
      // The widget store is only there on a phone.
    }
  }

  void _countNewRounds(TasbeehState before, TasbeehState after) {
    final ids = {...before.rounds.keys, ...after.rounds.keys};
    for (final id in ids) {
      // The iman heart counts a round only when the goal is 33 or more.
      if (after.goalFor(id) < ImanHeartRules.tasbeehRoundSize) continue;
      final extra = after.roundsFor(id) - before.roundsFor(id);
      for (var i = 0; i < extra; i++) {
        ImanHeartService.instance.addTasbeehRound();
      }
    }
  }

  void _set(TasbeehState next) {
    // The same clock the widget uses, so the two copies can be ordered.
    // A change in the same millisecond still moves the number forward.
    final now = DateTime.now().millisecondsSinceEpoch;
    final rev = now > state.rev ? now : state.rev + 1;
    final bumped = next.copyWith(rev: rev, loaded: true);
    state = bumped;
    _save(bumped);
  }

  Future<void> _save(TasbeehState value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kTasbeehKey, jsonEncode(value.toJson()));
    } catch (_) {
      // The count stays in memory for this visit.
    }
    afterSave?.call();
  }

  /// Counts one. Reaching the goal moves on to the next dhikr.
  TasbeehTap tap() {
    final id = state.dhikrId;
    final goal = state.goal;
    final next = state.isComplete ? 1 : state.count + 1;
    final completed = goal > 0 && next >= goal;
    _set(
      state.copyWith(
        dhikrId: completed ? nextTasbeehId(id) : id,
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
