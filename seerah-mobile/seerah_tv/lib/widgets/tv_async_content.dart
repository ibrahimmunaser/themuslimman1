import 'package:flutter/material.dart';

import '../screens/tv_link_code_screen.dart';
import '../services/part_assets_service.dart';
import '../services/tv_session_service.dart';
import '../theme/tv_colors.dart';
import 'tv_message.dart';

/// Generic loading/error/access-denied/empty wrapper for a part's content
/// tabs (slides, infographics, notes, flashcards, quiz), mirroring the
/// states [TvVideoPlayer] already handles for video. [fetch] re-runs on
/// Retry and whenever [partNumber] changes (e.g. the user picks a
/// different part without leaving this tab).
class TvAsyncContent<T> extends StatefulWidget {
  final int partNumber;
  final Future<T> Function() fetch;
  final Widget Function(BuildContext context, T data) builder;
  final bool Function(T data)? isEmpty;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;

  const TvAsyncContent({
    super.key,
    required this.partNumber,
    required this.fetch,
    required this.builder,
    this.isEmpty,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyTitle = 'Nothing here yet',
    this.emptySubtitle = 'This content isn\'t available for this part.',
  });

  @override
  State<TvAsyncContent<T>> createState() => _TvAsyncContentState<T>();
}

enum _LoadState { loading, ready, empty, accessDenied, error }

class _TvAsyncContentState<T> extends State<TvAsyncContent<T>> {
  _LoadState _state = _LoadState.loading;
  T? _data;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant TvAsyncContent<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.partNumber != widget.partNumber) {
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _state = _LoadState.loading);
    try {
      final data = await widget.fetch();
      if (!mounted) return;
      final empty = widget.isEmpty?.call(data) ?? false;
      setState(() {
        _data = data;
        _state = empty ? _LoadState.empty : _LoadState.ready;
      });
    } on PartAccessDeniedException {
      if (mounted) setState(() => _state = _LoadState.accessDenied);
    } catch (_) {
      if (mounted) setState(() => _state = _LoadState.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case _LoadState.loading:
        return Center(
          child: CircularProgressIndicator(color: TvColors.gold),
        );
      case _LoadState.accessDenied:
        final signedIn = TvSessionService.isSignedIn;
        return TvMessage(
          icon: Icons.lock_outline,
          accent: TvColors.gold,
          title: signedIn
              ? 'No active purchase on this account'
              : 'This part needs an account',
          subtitle: signedIn
              ? 'Part ${widget.partNumber} requires a purchase or subscription. '
                    'Buy one on your phone or at themuslimman.com, then retry.'
              : 'Part ${widget.partNumber} requires a purchase or subscription. '
                    'Sign in with the account you already purchased with on '
                    'your phone or the website.',
          actionLabel: signedIn ? null : 'Sign In',
          actionIcon: Icons.login,
          onAction: signedIn
              ? null
              : () async {
                  final linked = await Navigator.of(context).push<bool>(
                    MaterialPageRoute(builder: (_) => const TvLinkCodeScreen()),
                  );
                  if (linked == true) _load();
                },
          onRetry: _load,
        );
      case _LoadState.error:
        return TvMessage(
          icon: Icons.error_outline,
          accent: TvColors.textMuted,
          title: 'Couldn\'t load this content',
          subtitle: 'Check the connection and try again.',
          onRetry: _load,
        );
      case _LoadState.empty:
        return TvMessage(
          icon: widget.emptyIcon,
          accent: TvColors.textMuted,
          title: widget.emptyTitle,
          subtitle: widget.emptySubtitle,
          onRetry: _load,
        );
      case _LoadState.ready:
        return widget.builder(context, _data as T);
    }
  }
}
