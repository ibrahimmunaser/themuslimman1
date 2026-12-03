import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'tv_session_service.dart';

/// Returned by [TvAuthService.startLink] — kept in memory by the calling
/// screen (not persisted) for the lifetime of one code-linking attempt.
class TvLinkStart {
  final String code;
  final String deviceToken;
  final DateTime expiresAt;
  const TvLinkStart({
    required this.code,
    required this.deviceToken,
    required this.expiresAt,
  });
}

enum TvLinkPollStatus { pending, linked, expired }

class TvLinkPollResult {
  final TvLinkPollStatus status;
  final String? sessionToken;
  final String? fullName;
  const TvLinkPollResult({
    required this.status,
    this.sessionToken,
    this.fullName,
  });
}

/// Talks to the backend's TV-specific device-linking endpoints (see the
/// route handlers under app/api/tv/link on the website) and persists
/// whatever session they hand back via [TvSessionService]. This is the
/// TV's only way in — a Netflix/YouTube-TV-style "enter this code on your
/// phone" flow (see tv_link_code_screen.dart) — deliberately not a
/// typed-password form: having the code already implies the person on the
/// other end is signed into a real, already-purchased account, so there's
/// no separate credential check to duplicate here.
///
/// [startLink] + [pollLink] end with a raw session token saved via
/// [TvSessionService.save], after which every other API call in the app
/// (part_assets_service.dart, part_content_service.dart) starts sending it.
class TvAuthService {
  static const _baseUrl = 'https://themuslimman.com';

  static Future<TvLinkStart> startLink() async {
    final response = await http.post(Uri.parse('$_baseUrl/api/tv/link/start'));
    if (response.statusCode != 200) {
      throw Exception(
        'Could not start device linking (${response.statusCode}).',
      );
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return TvLinkStart(
      code: data['code'] as String,
      deviceToken: data['deviceToken'] as String,
      expiresAt: DateTime.parse(data['expiresAt'] as String),
    );
  }

  static Future<TvLinkPollResult> pollLink(String deviceToken) async {
    final uri = Uri.parse(
      '$_baseUrl/api/tv/link/poll',
    ).replace(queryParameters: {'deviceToken': deviceToken});
    final response = await http.get(uri);
    if (response.statusCode == 404) {
      return const TvLinkPollResult(status: TvLinkPollStatus.expired);
    }
    if (response.statusCode != 200) {
      throw Exception('Could not check link status (${response.statusCode}).');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    switch (data['status'] as String?) {
      case 'linked':
        final token = data['sessionToken'] as String?;
        if (token == null || token.isEmpty) {
          // Defensive: the server contract always sends sessionToken
          // alongside status:"linked", but if it's ever missing, treat it
          // as not-yet-linked rather than saving an empty/null token.
          return const TvLinkPollResult(status: TvLinkPollStatus.pending);
        }
        await TvSessionService.save(
          token: token,
          fullName: data['fullName'] as String?,
        );
        return TvLinkPollResult(
          status: TvLinkPollStatus.linked,
          sessionToken: token,
          fullName: data['fullName'] as String?,
        );
      case 'expired':
        return const TvLinkPollResult(status: TvLinkPollStatus.expired);
      default:
        return const TvLinkPollResult(status: TvLinkPollStatus.pending);
    }
  }

  /// Signs out of this TV only — a device-scoped session (see the doc
  /// comment on app/api/tv/link/complete for why each device gets its own
  /// Session row), so there's no server call needed here: the token
  /// simply stops being sent. The Session row it points to is harmless
  /// left behind until it naturally expires, same as any other stale
  /// browser session.
  static Future<void> signOut() => TvSessionService.clear();
}
