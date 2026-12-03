import 'dart:async';

import 'package:flutter/material.dart';

import '../services/tv_auth_service.dart';
import '../theme/tv_colors.dart';
import '../widgets/tv_focus_card.dart';
import '../widgets/tv_nav_chip.dart';

enum _State { starting, waiting, linked, expired, error }

/// Netflix/YouTube-TV-style device-linking: shows a short code, then polls
/// the backend every few seconds until the user enters that code at
/// themuslimman.com/activate on their phone or computer — see
/// tv_auth_service.dart and the route handlers under app/api/tv/link on
/// the website for the full flow.
class TvLinkCodeScreen extends StatefulWidget {
  const TvLinkCodeScreen({super.key});

  @override
  State<TvLinkCodeScreen> createState() => _TvLinkCodeScreenState();
}

class _TvLinkCodeScreenState extends State<TvLinkCodeScreen> {
  _State _state = _State.starting;
  TvLinkStart? _link;
  String? _fullName;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    _pollTimer?.cancel();
    setState(() => _state = _State.starting);
    try {
      final link = await TvAuthService.startLink();
      if (!mounted) return;
      setState(() {
        _link = link;
        _state = _State.waiting;
      });
      // Polling, not a push/websocket — this is a short-lived, low-traffic
      // flow (one code, up to 10 minutes), so a simple interval timer is
      // the simplest thing that works rather than standing up real-time
      // infrastructure for it.
      _pollTimer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
    } catch (_) {
      if (mounted) setState(() => _state = _State.error);
    }
  }

  Future<void> _poll() async {
    final link = _link;
    if (link == null) return;
    try {
      final result = await TvAuthService.pollLink(link.deviceToken);
      if (!mounted) return;
      switch (result.status) {
        case TvLinkPollStatus.linked:
          _pollTimer?.cancel();
          setState(() {
            _fullName = result.fullName;
            _state = _State.linked;
          });
          // Brief confirmation, then return to whichever screen pushed the
          // sign-in flow (the part screen's access-denied message, or the
          // home screen) so it can retry now that a session exists.
          Future.delayed(const Duration(milliseconds: 1200), () {
            if (mounted) Navigator.of(context).pop(true);
          });
        case TvLinkPollStatus.expired:
          _pollTimer?.cancel();
          if (mounted) setState(() => _state = _State.expired);
        case TvLinkPollStatus.pending:
          break; // keep waiting — no state change
      }
    } catch (_) {
      // A single transient network hiccup shouldn't interrupt the flow —
      // the next tick just tries again. The expiresAt countdown (not a
      // retry-count) is what actually ends this screen's waiting state.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TvColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(48, 28, 48, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TvFocusCard(
                onSelect: () => Navigator.of(context).maybePop(),
                child: const TvNavChip(icon: Icons.arrow_back, label: 'Back'),
              ),
              Expanded(child: Center(child: _body())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _body() {
    switch (_state) {
      case _State.starting:
        return CircularProgressIndicator(color: TvColors.gold);
      case _State.waiting:
        return _WaitingBody(link: _link!);
      case _State.linked:
        return _LinkedBody(fullName: _fullName);
      case _State.expired:
        return _ExpiredBody(onRetry: _start);
      case _State.error:
        return _ErrorBody(onRetry: _start);
    }
  }
}

class _WaitingBody extends StatelessWidget {
  final TvLinkStart link;
  const _WaitingBody({required this.link});

  @override
  Widget build(BuildContext context) {
    // "ABC123" -> "ABC 123" — easier to read off a screen and type back in
    // than one unbroken run of six characters.
    final formatted = link.code.length == 6
        ? '${link.code.substring(0, 3)} ${link.code.substring(3)}'
        : link.code;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'On your phone or computer, go to',
          style: TextStyle(color: TvColors.textSecondary, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          'themuslimman.com/activate',
          style: TextStyle(
            color: TvColors.gold,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 28),
          decoration: BoxDecoration(
            color: TvColors.card,
            border: Border.all(color: TvColors.gold, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            formatted,
            style: TextStyle(
              color: TvColors.textPrimary,
              fontSize: 56,
              fontWeight: FontWeight.bold,
              letterSpacing: 6,
            ),
          ),
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: TvColors.gold,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Waiting for you to enter the code…',
          style: TextStyle(color: TvColors.textMuted, fontSize: 14),
        ),
      ],
    );
  }
}

class _LinkedBody extends StatelessWidget {
  final String? fullName;
  const _LinkedBody({this.fullName});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, size: 56, color: Color(0xFF4CAF50)),
        const SizedBox(height: 16),
        Text(
          fullName != null ? 'Welcome, $fullName!' : 'Signed in!',
          style: TextStyle(
            color: TvColors.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _ExpiredBody extends StatelessWidget {
  final VoidCallback onRetry;
  const _ExpiredBody({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.timer_off_outlined,
          size: 48,
          color: TvColors.textMuted,
        ),
        const SizedBox(height: 16),
        Text(
          'That code expired',
          style: TextStyle(
            color: TvColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 20),
        TvFocusCard(
          autofocus: true,
          onSelect: onRetry,
          child: const TvNavChip(icon: Icons.refresh, label: 'Get a New Code'),
        ),
      ],
    );
  }
}

class _ErrorBody extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorBody({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, size: 48, color: TvColors.textMuted),
        const SizedBox(height: 16),
        Text(
          'Couldn\'t start device linking',
          style: TextStyle(
            color: TvColors.textPrimary,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Check the connection and try again.',
          style: TextStyle(color: TvColors.textMuted, fontSize: 14),
        ),
        const SizedBox(height: 20),
        TvFocusCard(
          autofocus: true,
          onSelect: onRetry,
          child: const TvNavChip(icon: Icons.refresh, label: 'Retry'),
        ),
      ],
    );
  }
}
