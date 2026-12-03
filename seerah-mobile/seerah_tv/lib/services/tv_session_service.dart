import 'package:shared_preferences/shared_preferences.dart';

/// Holds the signed-in session for the lifetime of the app and across
/// launches.
///
/// The phone app and website both authenticate via an httpOnly
/// "seerah_session" cookie, managed automatically by a browser or (on the
/// phone app) a Dio cookie jar. The TV has neither — it talks to the same
/// API with plain `http` requests — so the raw session token (exactly the
/// value that would otherwise live inside that cookie) is kept here and
/// sent back manually as a `Cookie: seerah_session=<token>` request header
/// on every authenticated call. See [cookieHeader] and its use in
/// part_assets_service.dart / part_content_service.dart.
///
/// A token arrives here one of two ways — see tv_auth_service.dart:
///   1. Device-linking code: the user links their already-paid account via
///      themuslimman.com/activate on their phone, and this app receives
///      the token by polling /api/tv/link/poll.
///   2. Typing their email + password directly into this app, which hits
///      /api/auth/signin and gets the token back via a Set-Cookie header.
class TvSessionService {
  TvSessionService._();

  static const _tokenKey = 'tv_session_token';
  static const _nameKey = 'tv_session_full_name';

  /// Cached in memory after [init] so every authenticated request doesn't
  /// have to round-trip through SharedPreferences.
  static String? _token;
  static String? _fullName;

  /// Must be awaited once before the app does anything that might need to
  /// know whether a session already exists (e.g. before the first part is
  /// opened) — called from main() before runApp().
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _fullName = prefs.getString(_nameKey);
  }

  static bool get isSignedIn => _token != null && _token!.isNotEmpty;
  static String? get fullName => _fullName;

  /// `null` when signed out — callers should omit the Cookie header
  /// entirely rather than send one with an empty value.
  static String? get cookieHeader =>
      _token == null ? null : 'seerah_session=$_token';

  static Future<void> save({required String token, String? fullName}) async {
    _token = token;
    _fullName = fullName;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    if (fullName != null) {
      await prefs.setString(_nameKey, fullName);
    }
  }

  static Future<void> clear() async {
    _token = null;
    _fullName = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_nameKey);
  }
}
