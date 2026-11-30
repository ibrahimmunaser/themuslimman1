import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favorited [DuaEntry] ids for the "Duas & Dhikr" library — on-device
/// only, same privacy posture as the rest of the Dua feature.
const _kDuaFavoritesKey = 'dua_library_favorite_ids';

class DuaFavoritesNotifier extends StateNotifier<Set<String>> {
  DuaFavoritesNotifier() : super(const {}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = (prefs.getStringList(_kDuaFavoritesKey) ?? const []).toSet();
  }

  Future<void> toggle(String entryId) async {
    final next = {...state};
    if (!next.remove(entryId)) next.add(entryId);
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kDuaFavoritesKey, next.toList());
  }

  bool isFavorite(String entryId) => state.contains(entryId);
}

final duaFavoritesProvider =
    StateNotifierProvider<DuaFavoritesNotifier, Set<String>>(
      (ref) => DuaFavoritesNotifier(),
    );

/// Du'as the user has marked with Read. Kept on this device only.
const _kDuaReadKey = 'dua_library_read_ids';

class DuaReadNotifier extends StateNotifier<Set<String>> {
  DuaReadNotifier() : super(const {}) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = (prefs.getStringList(_kDuaReadKey) ?? const []).toSet();
  }

  Future<void> mark(String entryId) async {
    if (state.contains(entryId)) return;
    state = {...state, entryId};
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_kDuaReadKey, state.toList());
  }
}

final duaReadProvider = StateNotifierProvider<DuaReadNotifier, Set<String>>(
  (ref) => DuaReadNotifier(),
);
