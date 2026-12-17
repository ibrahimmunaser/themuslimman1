import 'dart:math' show max;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart' show t, tv;
import '../services/quran_progress_service.dart';
import '../utils/quran_l10n.dart';

// ─────────────────────────────────────────────────── data models ──────────

class _LeaderRow {
  final int rank;
  final String name;
  final String? username;
  final int hasanat;
  final int verses;
  final bool isYou;
  const _LeaderRow({
    required this.rank,
    required this.name,
    this.username,
    required this.hasanat,
    required this.verses,
    required this.isYou,
  });
}

class _FriendsData {
  final String myCode;
  final List<({String userId, String name})> friends;
  final List<({String friendshipId, String userId, String name})> incoming;
  const _FriendsData({
    required this.myCode,
    required this.friends,
    required this.incoming,
  });
}

// ──────────────────────────────────────────────── main screen ─────────────

/// Quran leaderboard with Friends and Everyone tabs.
class QuranLeaderboardScreen extends ConsumerStatefulWidget {
  const QuranLeaderboardScreen({super.key});

  @override
  ConsumerState<QuranLeaderboardScreen> createState() =>
      _QuranLeaderboardScreenState();
}

class _QuranLeaderboardScreenState
    extends ConsumerState<QuranLeaderboardScreen>
    with SingleTickerProviderStateMixin {
  // Local (phone) stats — always shown
  QuranStats _today = const QuranStats();
  QuranStats _all = const QuranStats();

  // Which period is selected
  bool _allTime = false;

  // Tab: 0 = Friends, 1 = Everyone
  late TabController _tabCtrl;

  // Remote data
  List<_LeaderRow>? _friendsRows;
  List<_LeaderRow>? _everyoneRows;
  _FriendsData? _friendsData;

  // The caller's leaderboard username. `_usernameKnown` stays false until a
  // server response says (offline: no banner, nothing to set it against).
  String? _myUsername;
  String? _myDisplayName;
  bool _usernameKnown = false;

  bool _loadingFriends = false;
  bool _loadingEveryone = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _tabCtrl.addListener(_onTabChanged);
    _loadLocal();
    _prepare();
  }

  /// A silent guest account is enough. No email or password is asked for.
  /// The phone's reading is uploaded before the lists load, so an existing
  /// total can show up once a username is chosen.
  Future<void> _prepare() async {
    await ref.read(authProvider.notifier).ensureSession();
    if (!mounted) return;
    await QuranProgressService.instance.syncScoreToServer();
    if (!mounted) return;
    _loadFriends();
    _loadEveryone();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (!_tabCtrl.indexIsChanging) return;
    // Refresh when switching to a tab that has no data yet
    if (_tabCtrl.index == 0 && _friendsRows == null) _loadFriends();
    if (_tabCtrl.index == 1 && _everyoneRows == null) _loadEveryone();
  }

  Future<void> _loadLocal() async {
    final svc = QuranProgressService.instance;
    final today = await svc.statsFor(QuranStatsPeriod.today);
    final all = await svc.statsFor(QuranStatsPeriod.allTime);
    if (!mounted) return;
    setState(() {
      _today = today;
      _all = all;
      _ready = true;
    });
  }

  Future<void> _loadFriends() async {
    setState(() => _loadingFriends = true);
    try {
      final period = _allTime ? 'all' : 'today';
      final [lbRes, friendsRes] = await Future.wait([
        ApiClient.instance.dio.get<dynamic>(
          '/api/quran/leaderboard',
          queryParameters: {
            'scope': 'friends',
            'period': period,
            'date': _localDateKey(),
          },
          options: Options(validateStatus: (s) => s != null && s < 500),
        ),
        ApiClient.instance.dio.get<dynamic>(
          '/api/friends',
          options: Options(validateStatus: (s) => s != null && s < 500),
        ),
      ]);
      if (!mounted) return;

      List<_LeaderRow> rows = [];
      if (lbRes.statusCode == 200) {
        _rememberUsername(lbRes.data as Map<String, dynamic>);
        final raw = (lbRes.data as Map<String, dynamic>)['rows'] as List<dynamic>;
        rows = raw.map((e) {
          final m = e as Map<String, dynamic>;
          return _LeaderRow(
            rank: m['rank'] as int,
            name: m['name'] as String,
            username: m['username'] as String?,
            hasanat: m['hasanat'] as int,
            verses: m['verses'] as int,
            isYou: m['isYou'] as bool,
          );
        }).toList();
      }

      _FriendsData? fd;
      if (friendsRes.statusCode == 200) {
        final d = friendsRes.data as Map<String, dynamic>;
        _rememberUsername(d);
        fd = _FriendsData(
          myCode: d['myCode'] as String? ?? '',
          friends: (d['friends'] as List<dynamic>).map((e) {
            final m = e as Map<String, dynamic>;
            return (userId: m['userId'] as String, name: m['name'] as String);
          }).toList(),
          incoming: (d['incoming'] as List<dynamic>).map((e) {
            final m = e as Map<String, dynamic>;
            return (
              friendshipId: m['friendshipId'] as String,
              userId: m['userId'] as String,
              name: m['name'] as String,
            );
          }).toList(),
        );
      }

      setState(() {
        _friendsRows = rows;
        _friendsData = fd;
        _loadingFriends = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingFriends = false);
    }
  }

  Future<void> _loadEveryone() async {
    setState(() => _loadingEveryone = true);
    try {
      final period = _allTime ? 'all' : 'today';
      final res = await ApiClient.instance.dio.get<dynamic>(
        '/api/quran/leaderboard',
        queryParameters: {
          'scope': 'global',
          'period': period,
          'date': _localDateKey(),
        },
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
      if (!mounted) return;
      List<_LeaderRow> rows = [];
      if (res.statusCode == 200) {
        _rememberUsername(res.data as Map<String, dynamic>);
        final raw = (res.data as Map<String, dynamic>)['rows'] as List<dynamic>;
        rows = raw.map((e) {
          final m = e as Map<String, dynamic>;
          return _LeaderRow(
            rank: m['rank'] as int,
            name: m['name'] as String,
            username: m['username'] as String?,
            hasanat: m['hasanat'] as int,
            verses: m['verses'] as int,
            isYou: m['isYou'] as bool,
          );
        }).toList();
      }
      setState(() {
        _everyoneRows = rows;
        _loadingEveryone = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingEveryone = false);
    }
  }

  /// Appearing on Everyone needs a username only. An email is not required
  /// to look at the boards or to be listed.
  bool get _needsProfile => _usernameKnown && _myUsername == null;

  void _rememberUsername(Map<String, dynamic> data) {
    if (!data.containsKey('myUsername')) return;
    _myUsername = data['myUsername'] as String?;
    _myDisplayName = data['myDisplayName'] as String?;
    _usernameKnown = true;
  }

  void _onPeriodChanged(bool allTime) {
    setState(() {
      _allTime = allTime;
      _friendsRows = null;
      _everyoneRows = null;
    });
    _loadFriends();
    _loadEveryone();
  }

  @override
  Widget build(BuildContext context) {
    final localStats = _allTime ? _all : _today;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(qc(context, 'leaderboard')),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: AppColors.gold,
          labelColor: AppColors.gold,
          unselectedLabelColor: AppColors.textReadable,
          tabs: [
            Tab(text: qc(context, 'friends')),
            Tab(text: qc(context, 'everyone')),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                selectedBackgroundColor: AppColors.gold,
                selectedForegroundColor: AppColors.onGold,
              ),
              segments: [
                ButtonSegment(value: false, label: Text(qc(context, 'today'))),
                ButtonSegment(value: true, label: Text(qc(context, 'allTime'))),
              ],
              selected: {_allTime},
              onSelectionChanged: (s) => _onPeriodChanged(s.first),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: [
                _FriendsTab(
                  rows: _friendsRows,
                  loading: _loadingFriends,
                  localStats: _ready ? localStats : const QuranStats(),
                  friendsData: _friendsData,
                  onAddFriend: () => _openAddFriend(context),
                  onSetName: () => _openUsername(context),
                  onRefresh: _loadFriends,
                  myUsername: _myUsername,
                  myDisplayName: _myDisplayName,
                  needsUsername: _needsProfile,
                ),
                _EveryoneTab(
                  rows: _everyoneRows,
                  loading: _loadingEveryone,
                  onSetName: () => _openUsername(context),
                  myUsername: _myUsername,
                  myDisplayName: _myDisplayName,
                  needsUsername: _needsProfile,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddFriend(BuildContext ctx) async {
    // A username is enough to add a friend. No email is asked for here.
    if (_needsProfile) {
      await _openUsername(ctx);
      if (!ctx.mounted || _needsProfile) return;
    }
    await Navigator.of(ctx).push(
      MaterialPageRoute<void>(
        builder: (_) => _AddFriendScreen(
          myCode: _friendsData?.myCode ?? '',
          incoming: _friendsData?.incoming ?? [],
          onDone: () {
            setState(() => _friendsRows = null);
            _loadFriends();
          },
        ),
      ),
    );
  }

  Future<void> _openUsername(BuildContext ctx) async {
    final saved = await showDialog<_ProfileSaved>(
      context: ctx,
      builder: (_) => QuranProfileDialog(
        initialUsername: _myUsername,
        initialDisplayName: _myDisplayName,
      ),
    );
    if (saved == null) return;
    if (mounted) {
      setState(() {
        _myUsername = saved.username;
        _myDisplayName = saved.displayName;
        _usernameKnown = true;
        _friendsRows = null;
        _everyoneRows = null;
      });
      // Upload this phone's totals now, so the new row has the real score.
      await QuranProgressService.instance.syncScoreToServer();
      if (!mounted) return;
      _loadFriends();
      _loadEveryone();
    }
    // The server still wants the emailed link clicked for accounts with no
    // purchase yet. Say so rather than leaving it a surprise later.
    if (saved.createdAccount && saved.requiresVerification && ctx.mounted) {
      final lang = ref.read(courseLangProvider);
      await showDialog<void>(
        context: ctx,
        builder: (dctx) => AlertDialog(
          title: Text(
            saved.verificationEmailFailed
                ? t(lang, 'couldntSendVerification')
                : t(lang, 'checkYourEmail'),
          ),
          content: Text(
            tv(
              lang,
              saved.verificationEmailFailed
                  ? 'verifyEmailFailedBody'
                  : 'verifyEmailSentBody',
              {'email': saved.email ?? ''},
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dctx).pop(),
              child: Text(t(lang, 'gotIt')),
            ),
          ],
        ),
      );
    }
  }
}

// ───────────────────────────────────────────── Friends tab ───────────────

class _FriendsTab extends StatelessWidget {
  final List<_LeaderRow>? rows;
  final bool loading;
  final QuranStats localStats;
  final _FriendsData? friendsData;
  final VoidCallback onAddFriend;
  final VoidCallback onSetName;
  final VoidCallback onRefresh;
  final String? myUsername;
  final String? myDisplayName;
  final bool needsUsername;

  const _FriendsTab({
    required this.rows,
    required this.loading,
    required this.localStats,
    required this.friendsData,
    required this.onAddFriend,
    required this.onSetName,
    required this.onRefresh,
    required this.myUsername,
    required this.myDisplayName,
    required this.needsUsername,
  });

  @override
  Widget build(BuildContext context) {
    if (loading && rows == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final hasFriends = (friendsData?.friends.isNotEmpty ?? false);

    // The phone is the source of truth for your own numbers; the server may
    // hold more (for example after a reinstall), so show whichever is higher.
    final serverMe = (rows ?? const <_LeaderRow>[])
        .where((r) => r.isYou)
        .firstOrNull;
    final me = _LeaderRow(
      rank: 0,
      name: '',
      username: myUsername,
      hasanat: max(localStats.hasanat, serverMe?.hasanat ?? 0),
      verses: max(localStats.versesRead, serverMe?.verses ?? 0),
      isYou: true,
    );
    final ranked = [
      for (final r in rows ?? const <_LeaderRow>[])
        if (!r.isYou) r,
      me,
    ]..sort((a, b) {
        final byHasanat = b.hasanat.compareTo(a.hasanat);
        if (byHasanat != 0) return byHasanat;
        final byVerses = b.verses.compareTo(a.verses);
        if (byVerses != 0) return byVerses;
        // A tie goes to the other person so "You" is never ranked above
        // someone with identical numbers.
        return a.isYou == b.isYou ? 0 : (a.isYou ? 1 : -1);
      });

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (needsUsername) ...[
          _SetNameBanner(onTap: onSetName),
          const SizedBox(height: 12),
        ] else if (myUsername != null) ...[
          _UsernameChip(
            username: myUsername!,
            displayName: myDisplayName,
            onTap: onSetName,
          ),
          const SizedBox(height: 12),
        ],
        if (!hasFriends) ...[
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              qc(context, 'noFriendsYet'),
              style: TextStyle(color: AppColors.textReadable, height: 1.4),
            ),
          ),
        ],
        // Your row always shows, even offline, then friends ranked around it.
        for (var i = 0; i < ranked.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _RankCard(
            rank: i + 1,
            name: ranked[i].isYou
                ? qc(context, 'leaderboardYou')
                : ranked[i].name,
            username: ranked[i].username,
            hasanat: ranked[i].hasanat,
            verses: ranked[i].verses,
            isYou: ranked[i].isYou,
            highlight: ranked[i].isYou,
          ),
        ],
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: onAddFriend,
          icon: const Icon(Icons.person_add_outlined),
          label: Text(qc(context, 'addFriend')),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.gold,
            side: BorderSide(color: AppColors.gold),
          ),
        ),
        if (friendsData?.incoming.isNotEmpty == true) ...[
          const SizedBox(height: 20),
          Text(
            qc(context, 'friendRequests'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 8),
          for (final req in friendsData!.incoming)
            _IncomingRequestTile(
              friendshipId: req.friendshipId,
              name: req.name,
              onDone: onRefresh,
            ),
        ],
      ],
    );
  }
}

// ────────────────────────────────────────────── Everyone tab ─────────────

class _EveryoneTab extends StatelessWidget {
  final List<_LeaderRow>? rows;
  final bool loading;
  final VoidCallback onSetName;
  final String? myUsername;
  final String? myDisplayName;
  final bool needsUsername;

  const _EveryoneTab({
    required this.rows,
    required this.loading,
    required this.onSetName,
    required this.myUsername,
    required this.myDisplayName,
    required this.needsUsername,
  });

  @override
  Widget build(BuildContext context) {
    if (loading && rows == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final list = rows ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (needsUsername) ...[
          _SetNameBanner(onTap: onSetName),
          const SizedBox(height: 12),
        ] else if (myUsername != null) ...[
          _UsernameChip(
            username: myUsername!,
            displayName: myDisplayName,
            onTap: onSetName,
          ),
          const SizedBox(height: 12),
        ],
        if (list.isEmpty && !loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                qc(context, 'noScoresYet'),
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textReadable),
              ),
            ),
          ),
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _RankCard(
            rank: list[i].rank,
            name: list[i].isYou ? qc(context, 'leaderboardYou') : list[i].name,
            username: list[i].username,
            hasanat: list[i].hasanat,
            verses: list[i].verses,
            isYou: list[i].isYou,
            highlight: list[i].isYou,
          ),
        ],
      ],
    );
  }
}

// ───────────────────────────────────────────────── shared card ───────────

class _RankCard extends StatelessWidget {
  final int rank;
  final String name;
  final String? username;
  final int hasanat;
  final int verses;
  final bool isYou;
  final bool highlight;

  const _RankCard({
    required this.rank,
    required this.name,
    this.username,
    required this.hasanat,
    required this.verses,
    required this.isYou,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : String.fromCharCodes(trimmed.runes.take(1)).toUpperCase();

    return Card(
      key: isYou ? const ValueKey('leaderboard-you') : null,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: highlight
            ? BorderSide(color: AppColors.gold, width: 1.5)
            : BorderSide(color: Colors.transparent),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$rank',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: rank <= 3 ? AppColors.gold : AppColors.textReadable,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 20,
              backgroundColor: highlight ? AppColors.gold : AppColors.surface,
              child: Text(
                initial,
                style: TextStyle(
                  color: highlight ? AppColors.onGold : AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: highlight ? AppColors.gold : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    // "@handle · 30 verses". The handle is what makes two
                    // people called Ahmad distinguishable.
                    [
                      if (username != null && username != name) '@$username',
                      '${_fmt(verses)} ${qc(context, 'verses')}',
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textReadable,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              children: [
                const Icon(Icons.favorite, color: Color(0xFFE25555), size: 20),
                Text(
                  _fmtK(hasanat),
                  key: isYou ? const ValueKey('leaderboard-score') : null,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: highlight ? AppColors.gold : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────────── Username chip ──────────────────

/// Your own username, tappable to change it.
class _UsernameChip extends StatelessWidget {
  final String username;
  final String? displayName;
  final VoidCallback onTap;
  const _UsernameChip({
    required this.username,
    required this.displayName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.alternate_email, size: 16, color: AppColors.gold),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  displayName == null ? username : '$displayName · $username',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.gold,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(Icons.edit_outlined, size: 14, color: AppColors.textReadable),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────── Set name banner ────────────────

class _SetNameBanner extends StatelessWidget {
  final VoidCallback onTap;
  const _SetNameBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.gold, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                qc(context, 'chooseUsername'),
                style: TextStyle(color: AppColors.gold, fontSize: 13),
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.gold, size: 18),
          ],
        ),
      ),
    );
  }
}

// ──────────────────────────────────── Incoming request tile ──────────────

class _IncomingRequestTile extends StatefulWidget {
  final String friendshipId;
  final String name;
  final VoidCallback onDone;

  const _IncomingRequestTile({
    required this.friendshipId,
    required this.name,
    required this.onDone,
  });

  @override
  State<_IncomingRequestTile> createState() => _IncomingRequestTileState();
}

class _IncomingRequestTileState extends State<_IncomingRequestTile> {
  bool _loading = false;
  bool _resolved = false;

  Future<void> _respond(String action) async {
    setState(() => _loading = true);
    try {
      await ApiClient.instance.dio.post<dynamic>(
        '/api/friends/respond',
        data: {'friendshipId': widget.friendshipId, 'action': action},
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
      if (mounted) setState(() => _resolved = true);
      widget.onDone();
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_resolved) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.surface,
            child: Text(
              widget.name.isNotEmpty
                  ? widget.name.substring(0, 1).toUpperCase()
                  : '?',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (_loading)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else ...[
            TextButton(
              onPressed: () => _respond('decline'),
              child: Text(
                qc(context, 'decline'),
                style: TextStyle(color: AppColors.textReadable),
              ),
            ),
            const SizedBox(width: 4),
            FilledButton(
              onPressed: () => _respond('accept'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.gold),
              child: Text(
                qc(context, 'accept'),
                style: TextStyle(color: AppColors.onGold),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────────────────────── Add friend screen ─────────────

class _AddFriendScreen extends StatefulWidget {
  final String myCode;
  final List<({String friendshipId, String userId, String name})> incoming;
  final VoidCallback onDone;

  const _AddFriendScreen({
    required this.myCode,
    required this.incoming,
    required this.onDone,
  });

  @override
  State<_AddFriendScreen> createState() => _AddFriendScreenState();
}

class _AddFriendScreenState extends State<_AddFriendScreen> {
  final _ctrl = TextEditingController();
  bool _sending = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final code = _ctrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() {
      _sending = true;
      _error = null;
      _success = null;
    });
    try {
      final res = await ApiClient.instance.dio.post<dynamic>(
        '/api/friends',
        data: {'code': code},
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
      if (!mounted) return;
      final data = res.data as Map<String, dynamic>?;
      if (res.statusCode == 200) {
        final accepted = data?['accepted'] == true;
        setState(() {
          _success = qc(context, accepted ? 'friendAdded' : 'requestSent');
          _ctrl.clear();
          _sending = false;
        });
        widget.onDone();
      } else {
        final serverError = data?['error'] as String? ?? '';
        String msg;
        if (serverError.contains('not found')) {
          msg = qc(context, 'codeNotFound');
        } else if (serverError.contains('Already friends')) {
          msg = qc(context, 'alreadyFriends');
        } else if (serverError.contains('pending')) {
          msg = qc(context, 'requestPending');
        } else {
          msg = serverError;
        }
        setState(() {
          _error = msg;
          _sending = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(qc(context, 'addFriend'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── My code ──
          Text(
            qc(context, 'yourFriendCode'),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: widget.myCode));
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(widget.myCode),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.myCode,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  Icon(Icons.copy_outlined, color: AppColors.gold, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          // ── Enter code ──
          TextField(
            controller: _ctrl,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: qc(context, 'enterFriendCode'),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              errorText: _error,
            ),
            onSubmitted: (_) => _send(),
          ),
          if (_success != null) ...[
            const SizedBox(height: 8),
            Text(
              _success!,
              style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _sending ? null : _send,
            style: FilledButton.styleFrom(backgroundColor: AppColors.gold),
            child: _sending
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    qc(context, 'sendRequest'),
                    style: TextStyle(color: AppColors.onGold),
                  ),
          ),
          // ── Incoming requests ──
          if (widget.incoming.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              qc(context, 'friendRequests'),
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            for (final req in widget.incoming)
              _IncomingRequestTile(
                friendshipId: req.friendshipId,
                name: req.name,
                onDone: widget.onDone,
              ),
          ],
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────── Username dialog ───────────

final _usernameRe = RegExp(r'^[a-z0-9_]{3,20}$');

class _ProfileSaved {
  final String username;
  final String? displayName;
  final bool createdAccount;
  final bool requiresVerification;
  final bool verificationEmailFailed;
  final String? email;
  const _ProfileSaved({
    required this.username,
    required this.displayName,
    this.createdAccount = false,
    this.requiresVerification = false,
    this.verificationEmailFailed = false,
    this.email,
  });
}

/// The "join the leaderboard" form: name, username and, for a guest, an
/// email and password. Public only so widget tests can open it directly.
@visibleForTesting
class QuranProfileDialog extends ConsumerStatefulWidget {
  final String? initialUsername;
  final String? initialDisplayName;

  /// A device-only guest must also add an email and password to join.
  final bool needsAccount;
  const QuranProfileDialog({
    super.key,
    this.initialUsername,
    this.initialDisplayName,
    this.needsAccount = false,
  });

  @override
  ConsumerState<QuranProfileDialog> createState() => QuranProfileDialogState();
}

class QuranProfileDialogState extends ConsumerState<QuranProfileDialog> {
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.initialDisplayName ?? '');
  late final TextEditingController _userCtrl =
      TextEditingController(text: widget.initialUsername ?? '');
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _saving = false;
  String? _userError;
  String? _emailError;
  String? _passError;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _userCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final username = _userCtrl.text.trim().toLowerCase();
    final displayName = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final password = _passCtrl.text;

    String? userError;
    String? emailError;
    String? passError;
    if (!_usernameRe.hasMatch(username)) {
      userError = qc(context, 'usernameInvalid');
    }
    if (widget.needsAccount) {
      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
        emailError = qc(context, 'emailInvalid');
      }
      if (password.length < 8) passError = qc(context, 'passwordShort');
    }
    if (userError != null || emailError != null || passError != null) {
      setState(() {
        _userError = userError;
        _emailError = emailError;
        _passError = passError;
      });
      return;
    }
    if (!widget.needsAccount &&
        username == widget.initialUsername &&
        displayName == (widget.initialDisplayName ?? '')) {
      Navigator.of(context).pop(null);
      return;
    }
    setState(() {
      _saving = true;
      _userError = null;
      _emailError = null;
      _passError = null;
    });
    try {
      // 1) Claim the username first, so a taken name fails before any
      //    account is created.
      final res = await ApiClient.instance.dio.post<dynamic>(
        '/api/account/username',
        data: {'username': username, 'displayName': displayName},
        options: Options(validateStatus: (s) => s != null && s < 500),
      );
      if (!mounted) return;
      final status = res.statusCode;
      if (status != 200) {
        setState(() {
          _userError = status == 409
              ? qc(context, 'usernameTaken')
              : qc(context, 'usernameInvalid');
          _saving = false;
        });
        return;
      }
      final saved = (res.data as Map<String, dynamic>?)?['displayName'];
      final savedName = saved is String && saved.isNotEmpty ? saved : null;

      if (!widget.needsAccount) {
        Navigator.of(context).pop(
          _ProfileSaved(username: username, displayName: savedName),
        );
        return;
      }

      // 2) Turn this guest into a real account in place: same account, so
      //    the purchase, progress, username and score all stay attached.
      final upgraded = await ref
          .read(authProvider.notifier)
          .upgradeAccount(
            savedName ?? username,
            email,
            password,
          );
      if (!mounted) return;
      if (!upgraded.success) {
        setState(() {
          if (upgraded.accountExists) {
            _emailError = qc(context, 'emailInUse');
          } else {
            _emailError = upgraded.error ?? qc(context, 'emailInvalid');
          }
          _saving = false;
        });
        return;
      }
      Navigator.of(context).pop(
        _ProfileSaved(
          username: username,
          displayName: savedName,
          createdAccount: true,
          requiresVerification: upgraded.requiresVerification,
          verificationEmailFailed: upgraded.verificationEmailFailed,
          email: email,
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(qc(context, 'yourProfile')),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.needsAccount) ...[
              Text(
                qc(context, 'accountNote'),
                style: TextStyle(
                  color: AppColors.textReadable,
                  fontSize: 12.5,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _nameCtrl,
              maxLength: 40,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: qc(context, 'displayNameOptional'),
              ),
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _userCtrl,
              autofocus: widget.initialUsername == null,
              maxLength: 20,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: widget.needsAccount
                  ? TextInputAction.next
                  : TextInputAction.done,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_]')),
              ],
              decoration: InputDecoration(
                prefixText: '@',
                labelText: qc(context, 'username'),
                errorText: _userError,
              ),
              onChanged: (_) {
                if (_userError != null) setState(() => _userError = null);
              },
              onSubmitted: (_) {
                if (!widget.needsAccount) _save();
              },
            ),
            if (widget.needsAccount) ...[
              const SizedBox(height: 8),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: qc(context, 'emailLabel'),
                  errorText: _emailError,
                  errorMaxLines: 3,
                ),
                onChanged: (_) {
                  if (_emailError != null) setState(() => _emailError = null);
                },
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passCtrl,
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: qc(context, 'passwordLabel'),
                  helperText: qc(context, 'passwordShort'),
                  errorText: _passError,
                ),
                onChanged: (_) {
                  if (_passError != null) setState(() => _passError = null);
                },
                onSubmitted: (_) => _save(),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              qc(context, 'usernameHint'),
              style: TextStyle(color: AppColors.textReadable, fontSize: 12),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(qc(context, 'cancel')),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(backgroundColor: AppColors.gold),
          child: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(qc(context, 'save'), style: TextStyle(color: AppColors.onGold)),
        ),
      ],
    );
  }
}

// ───────────────────────────────────────── format helpers ────────────────

String _fmtK(int n) {
  if (n >= 1000000) {
    final t = (n / 1000000).toStringAsFixed(1);
    return t.endsWith('.0') ? '${n ~/ 1000000}M' : '${t}M';
  }
  if (n >= 1000) {
    final t = (n / 1000).toStringAsFixed(1);
    return t.endsWith('.0') ? '${n ~/ 1000}K' : '${t}K';
  }
  return '$n';
}

String _fmt(int n) => _fmtK(n);

/// This phone's calendar day as `yyyy-mm-dd`, the same key the reading log
/// and the score upload use, so "Today" means the user's own day.
String _localDateKey([DateTime? now]) {
  final d = now ?? DateTime.now();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
