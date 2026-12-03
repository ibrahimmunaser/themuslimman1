import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../screens/tv_link_code_screen.dart';
import '../services/part_assets_service.dart';
import '../services/tv_session_service.dart';
import '../theme/tv_colors.dart';
import 'tv_message.dart';

/// Real video playback for a Seerah part, fetched straight from production
/// (see part_assets_service.dart). Only the free preview part (15) will
/// actually play here today — every other part surfaces the same
/// access-denied message the phone app's paywall would otherwise show,
/// since this scaffold has no login/purchase flow yet.
class TvVideoPlayer extends StatefulWidget {
  final int partNumber;
  const TvVideoPlayer({super.key, required this.partNumber});

  @override
  State<TvVideoPlayer> createState() => _TvVideoPlayerState();
}

enum _LoadState { loading, ready, accessDenied, error }

class _TvVideoPlayerState extends State<TvVideoPlayer> {
  _LoadState _state = _LoadState.loading;
  VideoPlayerController? _videoCtrl;
  ChewieController? _chewieCtrl;
  final FocusNode _playerFocusNode = FocusNode(debugLabel: 'tv-video-player');
  bool _playerFocused = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _state = _LoadState.loading);
    try {
      final assets = await PartAssetsService.fetch(widget.partNumber);
      final url = assets.videoUrl;
      if (url == null || url.isEmpty) {
        if (mounted) setState(() => _state = _LoadState.error);
        return;
      }

      final videoCtrl = VideoPlayerController.networkUrl(Uri.parse(url));
      await videoCtrl.initialize();
      if (!mounted) {
        await videoCtrl.dispose();
        return;
      }

      _videoCtrl = videoCtrl;
      _chewieCtrl = ChewieController(
        videoPlayerController: videoCtrl,
        // Chewie's built-in Material controls (play button, scrubber) are
        // plain GestureDetectors with no Focus node of their own, so a TV
        // remote's D-pad can never reach them — there is no cursor to tap
        // with. Autoplay here so selecting a part actually starts playback
        // without requiring an unreachable tap; Select/Left/Right on
        // _playerFocusNode below (wired up in build()) cover pause/seek.
        autoPlay: true,
        looping: false,
        aspectRatio: 16 / 9,
        allowFullScreen: false,
        // Keep it simple for the TV scaffold — the phone app's full set
        // (deviceOrientationsOnEnterFullScreen, allowedScreenSleep, etc. —
        // see seerah_app/lib/features/course/widgets/video_tab.dart) can be
        // ported over once this becomes the real TV player.
        materialProgressColors: ChewieProgressColors(
          playedColor: TvColors.gold,
          handleColor: TvColors.gold,
          bufferedColor: TvColors.gold.withValues(alpha: 0.3),
          backgroundColor: TvColors.border,
        ),
      );
      setState(() => _state = _LoadState.ready);
    } on PartAccessDeniedException {
      if (mounted) setState(() => _state = _LoadState.accessDenied);
    } catch (_) {
      if (mounted) setState(() => _state = _LoadState.error);
    }
  }

  @override
  void dispose() {
    _chewieCtrl?.dispose();
    _videoCtrl?.dispose();
    _playerFocusNode.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    final ctrl = _videoCtrl;
    if (ctrl == null) return;
    if (ctrl.value.isPlaying) {
      ctrl.pause();
    } else {
      ctrl.play();
    }
  }

  void _seekBy(Duration offset) {
    final ctrl = _videoCtrl;
    if (ctrl == null) return;
    final target = ctrl.value.position + offset;
    final clamped = target < Duration.zero
        ? Duration.zero
        : (target > ctrl.value.duration ? ctrl.value.duration : target);
    ctrl.seekTo(clamped);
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
          title: 'Couldn\'t load this video',
          subtitle: 'Check the connection and try again.',
          onRetry: _load,
        );
      case _LoadState.ready:
        // Actions must wrap Focus (not the other way around) — see
        // tv_focus_card.dart for why: WidgetsApp's default shortcuts
        // (Select/Enter -> ActivateIntent, DPAD_LEFT/RIGHT -> Directional
        // intents we handle ourselves via onKeyEvent) resolve by searching
        // *upward* from the focused node for a matching Actions handler.
        return Actions(
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                _togglePlayPause();
                return null;
              },
            ),
          },
          child: Focus(
            focusNode: _playerFocusNode,
            autofocus: true,
            onFocusChange: (focused) =>
                setState(() => _playerFocused = focused),
            onKeyEvent: (node, event) {
              if (event is! KeyDownEvent) return KeyEventResult.ignored;
              if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                _seekBy(const Duration(seconds: -10));
                return KeyEventResult.handled;
              }
              if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
                _seekBy(const Duration(seconds: 10));
                return KeyEventResult.handled;
              }
              return KeyEventResult.ignored;
            },
            child: GestureDetector(
              onTap: _togglePlayPause,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  border: _playerFocused
                      ? Border.all(color: TvColors.gold, width: 3)
                      : null,
                ),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: AbsorbPointer(
                      // Swallow touches meant for Chewie's own unreachable
                      // controls; our GestureDetector above handles taps,
                      // and Select/Left/Right above handle the remote.
                      child: Chewie(controller: _chewieCtrl!),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
    }
  }
}
