import 'dart:convert';

import 'package:http/http.dart' as http;

import 'tv_session_service.dart';

/// Thrown when the API says this part needs an account/purchase (every part
/// except the free preview, #15). Once signed in (see tv_auth_service.dart)
/// with an account that has an active purchase/subscription, this stops
/// being thrown for the parts that account has unlocked.
class PartAccessDeniedException implements Exception {
  final int statusCode;
  const PartAccessDeniedException(this.statusCode);
}

class PartAssets {
  final String? videoUrl;
  final String? audioUrl;
  final String? thumbnailUrl;

  const PartAssets({this.videoUrl, this.audioUrl, this.thumbnailUrl});

  factory PartAssets.fromJson(Map<String, dynamic> json) => PartAssets(
    videoUrl: json['videoUrl'] as String?,
    audioUrl: json['audioUrl'] as String?,
    thumbnailUrl: json['thumbnailUrl'] as String?,
  );
}

/// Talks directly to the same production endpoint seerah_app's
/// part_provider.dart uses (`/api/part/:n/assets`) — see
/// seerah-mobile/seerah_app/lib/core/providers/part_provider.dart and
/// app/api/part/[partNumber]/assets/route.ts on the website. The free
/// preview part (AppConstants.kFreePartNumber = 15 on the phone app) always
/// returns a playable URL with no auth at all; every other part needs the
/// signed-in session's Cookie header (see [TvSessionService]) to belong to
/// an account with an active purchase/subscription, or the API responds
/// 401/403 per lib/part-access.ts's `requirePartAccess`, thrown here as
/// [PartAccessDeniedException] so the UI can show an honest message instead
/// of a broken player.
class PartAssetsService {
  static const _baseUrl = 'https://themuslimman.com';

  static Future<PartAssets> fetch(int partNumber, {String lang = 'en'}) async {
    final uri = Uri.parse('$_baseUrl/api/part/$partNumber/assets?lang=$lang');
    final cookie = TvSessionService.cookieHeader;
    final response = await http.get(
      uri,
      headers: cookie == null ? null : {'Cookie': cookie},
    );

    if (response.statusCode == 401 || response.statusCode == 403) {
      throw PartAccessDeniedException(response.statusCode);
    }
    if (response.statusCode != 200) {
      throw Exception('Failed to load part assets (${response.statusCode})');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return PartAssets.fromJson(data);
  }
}
