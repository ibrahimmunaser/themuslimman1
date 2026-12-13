import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/parts_data.dart';
import '../../../core/router/safe_pop.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_icons.dart';
import '../../../core/widgets/profile_avatar_button.dart';
import '../widgets/video_tab.dart';
import '../widgets/read_tab.dart';
import '../../../core/utils/system_insets.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/audio_tab.dart';
import '../widgets/visuals_tab.dart';
import '../../../l10n/app_strings.dart';

// ── Part overview screen ──────────────────────────────────────────────────────

class PartScreen extends ConsumerStatefulWidget {
  final int partNumber;

  /// When set, automatically opens this asset viewer immediately after mount.
  /// Values: 'video' | 'read' | 'flashcards' | 'quiz' | 'slides' | 'infographics' | 'audio' | 'mindmap'
  final String? initialTab;
  const PartScreen({super.key, required this.partNumber, this.initialTab});

  @override
  ConsumerState<PartScreen> createState() => _PartScreenState();
}

class _PartScreenState extends ConsumerState<PartScreen> {
  int get partNumber => widget.partNumber;

  /// Ensures deep-link `initialTab` opens at most once, even across auth
  /// loading → ready transitions that previously caused `_autoOpen` to bail
  /// on `_isLocked` during restore and never retry.
  bool _autoOpenDone = false;

  @override
  void initState() {
    super.initState();
    // Record visit for progress tracking as soon as the screen loads.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _markViewedIfAllowed();
      if (widget.initialTab != null) _autoOpen();
    });
  }

  bool _viewedMarked = false;

  /// Records the visit, but only when the learner can actually see the part:
  /// the free part, or a paid part once access is confirmed. A locked part
  /// shows the paywall, and counting it as "studied" inflated the progress
  /// screen and could push the monotonic "continue where you left off" card
  /// to a part the user cannot open. While auth is still restoring the
  /// decision is deferred (see the authProvider listener in build()).
  void _markViewedIfAllowed() {
    if (_viewedMarked) return;
    final auth = ref.read(authProvider);
    final isFree = widget.partNumber == AppConstants.kFreePartNumber;
    if (!isFree && (auth.isLoading || !auth.hasAccess)) return;
    _viewedMarked = true;
    ref.read(progressProvider.notifier).markPartViewed(widget.partNumber);
  }

  /// True for a locked (paid, no access) part — must be checked before EVERY
  /// asset-open path, not just build()'s own paywall render. build() gates
  /// its own return value on this, but _autoOpen()/_openAssetWhenReady()
  /// used to skip it entirely: for any deep-linked/tab-initiated navigation
  /// (`?tab=...` query param — e.g. quiz_history_screen's row tap, which has
  /// no access check of its own either) into a part the user no longer has
  /// access to, build() would render the paywall for one frame and then this
  /// already-scheduled callback would push the real, unlocked content right
  /// on top of it.
  bool get _isLocked =>
      widget.partNumber != AppConstants.kFreePartNumber &&
      !ref.read(authProvider).hasAccess;

  void _autoOpen() {
    if (!mounted || _autoOpenDone || widget.initialTab == null) return;
    final auth = ref.read(authProvider);
    // Wait out auth restore — during loading hasAccess is false, so paid
    // parts look locked and we'd permanently skip the deep-link open.
    if (widget.partNumber != AppConstants.kFreePartNumber && auth.isLoading) {
      return;
    }
    // Locked: do NOT set _autoOpenDone — wait for access restore / purchase
    // so the deep-link can retry via the authProvider listener.
    if (_isLocked) return;
    _autoOpenDone = true;
    final lang = ref.read(courseLangProvider);
    final tab = widget.initialTab;
    switch (tab) {
      case 'video':
        _open(
          context,
          title: tv(lang, 'watchPartN', {'n': partNumber}),
          child: VideoTab(partNumber: partNumber),
        );
      case 'briefing':
        _open(
          context,
          title: tv(lang, 'briefingPartN', {'n': partNumber}),
          child: ReadTab(partNumber: partNumber, initialSection: 0),
        );
      case 'facts':
        _open(
          context,
          title: tv(lang, 'keyFactsPartN', {'n': partNumber}),
          child: ReadTab(partNumber: partNumber, initialSection: 1),
        );
      case 'read':
        _open(
          context,
          title: tv(lang, 'readPartN', {'n': partNumber}),
          child: ReadTab(partNumber: partNumber),
        );
      case 'flashcards':
        _open(
          context,
          title: tv(lang, 'flashcardsPartN', {'n': partNumber}),
          child: FlashcardsTab(partNumber: partNumber),
        );
      case 'quiz':
        _open(
          context,
          title: tv(lang, 'quizPartN', {'n': partNumber}),
          child: QuizTab(partNumber: partNumber),
        );
      case 'slides':
        _open(
          context,
          title: t(lang, 'visuals'),
          child: VisualsTab(partNumber: partNumber, initialIndex: 0),
        );
      case 'infographics':
        _open(
          context,
          title: t(lang, 'visuals'),
          child: VisualsTab(partNumber: partNumber, initialIndex: 1),
        );
      case 'audio':
        _openAssetWhenReady(
          urlGetter: (a) => a.audioUrl,
          title: tv(lang, 'audioPartN', {'n': partNumber}),
          builder: (url) => AudioTab(
            audioUrl: url,
            partNumber: partNumber,
            partTitle: PARTS
                .firstWhere(
                  (p) => p.partNumber == partNumber,
                  orElse: () => PARTS.first,
                )
                .localizedTitle(lang),
          ),
        );
      case 'mindmap':
        _open(
          context,
          title: t(lang, 'visuals'),
          child: VisualsTab(partNumber: partNumber, initialIndex: 2),
        );
    }
  }

  /// Waits up to 8s for the partAssetsProvider to resolve, then opens the viewer.
  /// Unlike every other tab (video/read/flashcards/quiz/slides/infographics),
  /// audio/mindmap need their URL known *before* the widget is constructed,
  /// so a genuinely-missing asset or a slow/failed fetch used to fail
  /// completely silently — the user just lands on the bare Part screen with
  /// no explanation. Surface a SnackBar in both dead-end cases instead.
  Future<void> _openAssetWhenReady({
    required String? Function(PartAssets) urlGetter,
    required String title,
    required Widget Function(String url) builder,
  }) async {
    if (_isLocked) return;
    final existingState = ref.read(partAssetsProvider(partNumber));
    final existing = existingState.valueOrNull;
    if (existing != null) {
      final url = urlGetter(existing);
      if (url != null) {
        if (mounted) _open(context, title: title, child: builder(url));
      } else {
        _notifyAssetUnavailable(title);
      }
      return;
    }
    if (existingState.hasError) {
      _notifyAssetUnavailable(title);
      return;
    }
    // Assets are still loading — wait for them
    for (var i = 0; i < 16; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 500));
      if (!mounted || _isLocked) return;
      final assetsState = ref.read(partAssetsProvider(partNumber));
      final assets = assetsState.valueOrNull;
      if (assets != null) {
        final url = urlGetter(assets);
        if (url != null) {
          if (mounted) _open(context, title: title, child: builder(url));
        } else {
          _notifyAssetUnavailable(title);
        }
        return;
      }
      if (assetsState.hasError) {
        _notifyAssetUnavailable(title);
        return;
      }
    }
    _notifyAssetUnavailable(title);
  }

  void _notifyAssetUnavailable(String title) {
    if (!mounted) return;
    final lang = ref.read(courseLangProvider);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(tv(lang, 'assetNotAvailableGeneric', {'title': title})),
          backgroundColor: Colors.red.shade700,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final currentLang = ref.watch(courseLangProvider);
    final part = PARTS.firstWhere(
      (p) => p.partNumber == partNumber,
      orElse: () => PARTS.first,
    );
    final eraColor = AppColors.forEra(part.era);

    final authState = ref.watch(authProvider);
    final isPaidPart = partNumber != AppConstants.kFreePartNumber;
    final hasAccess = authState.hasAccess;

    // Deep-link retry: initial postFrameCallback often runs while auth is
    // still restoring (paid parts look locked). Re-attempt once auth settles
    // or the user gains access mid-session.
    ref.listen(authProvider, (prev, next) {
      // Access confirmed after the first frame (auth restore / purchase):
      // record the visit now.
      if (!_viewedMarked && !next.isLoading && next.hasAccess) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _markViewedIfAllowed();
        });
      }
      if (widget.initialTab == null || _autoOpenDone) return;
      final leftLoading = (prev?.isLoading ?? true) && !next.isLoading;
      final gainedAccess = !(prev?.hasAccess ?? false) && next.hasAccess;
      if (leftLoading || gainedAccess) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _autoOpen();
        });
      }
    });

    // Auth is still restoring (e.g. cold start / session refresh) — avoid
    // flashing the paywall at a legitimately-entitled user before `hasAccess`
    // has a real value to check.
    if (isPaidPart && authState.isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator(color: AppColors.gold)),
      );
    }

    if (isPaidPart && !hasAccess) {
      return _PaywallScreen(
        partNumber: partNumber,
        eraColor: eraColor,
        partTitle: part.localizedTitle(currentLang),
        lang: currentLang,
      );
    }

    final assetsAsync = ref.watch(partAssetsProvider(partNumber));
    final isFreePart = partNumber == AppConstants.kFreePartNumber;
    final isFreeSample = isFreePart && !hasAccess;

    // Returns true only once the API confirms the URL exists.
    // While loading: free parts show as available (tap triggers wait-and-open),
    // paid parts show as locked until confirmed.
    bool assetAvailable(bool Function(PartAssets) hasUrl) {
      return assetsAsync.whenOrNull(data: hasUrl) ?? isFreePart;
    }

    // Arabic, Urdu and Persian all read right-to-left.
    final isRtl = isRtlCourseLang(currentLang);

    return Directionality(
      textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.gold.withValues(alpha: 0.18),
                    AppColors.background,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            icon: const BackIcon(size: 20),
                            tooltip: t(currentLang, 'back'),
                            onPressed: () => safePop(context),
                          ),
                          const Spacer(),
                          const ProfileAvatarButton(),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                if (isFreeSample)
                                  Flexible(
                                    child: _Pill(
                                      label: tv(currentLang, 'partFreeLesson', {
                                        'n': partNumber,
                                      }),
                                      color: AppColors.gold,
                                    ),
                                  )
                                else ...[
                                  Flexible(
                                    child: _Pill(
                                      label: tv(currentLang, 'partN', {
                                        'n': partNumber,
                                      }),
                                      color: AppColors.gold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: _Pill(
                                      label: _eraName(part.era, currentLang),
                                      color: AppColors.gold,
                                      faint: true,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              part.localizedTitle(currentLang),
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              part.localizedSubtitle(currentLang),
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final textScale = MediaQuery.textScalerOf(context).scale(1);
                  final scroll =
                      constraints.maxHeight < 280 || textScale > 1.25;
                  final tiles = <_MenuTileData>[
                    _MenuTileData(
                      icon: Icons.play_circle_fill_rounded,
                      color: const Color(0xFF5A90B0),
                      title: t(currentLang, 'watch'),
                      highlighted: isFreeSample,
                      available: assetAvailable((a) => a.videoUrl != null),
                      onTap: () => _open(
                        context,
                        title: tv(currentLang, 'watchPartN', {'n': partNumber}),
                        child: VideoTab(partNumber: partNumber),
                      ),
                    ),
                    _MenuTileData(
                      icon: Icons.headphones_rounded,
                      color: const Color(0xFF9A7AB8),
                      title: t(currentLang, 'listen'),
                      available: assetAvailable((a) => a.audioUrl != null),
                      onTap: () {
                        final assets = assetsAsync.valueOrNull;
                        if (assets?.audioUrl != null) {
                          _open(
                            context,
                            title: tv(currentLang, 'listenPartN', {
                              'n': partNumber,
                            }),
                            child: AudioTab(
                              audioUrl: assets!.audioUrl!,
                              partNumber: partNumber,
                              partTitle: part.localizedTitle(currentLang),
                            ),
                          );
                        } else if (isFreePart) {
                          _openAssetWhenReady(
                            urlGetter: (a) => a.audioUrl,
                            title: tv(currentLang, 'listenPartN', {
                              'n': partNumber,
                            }),
                            builder: (url) => AudioTab(
                              audioUrl: url,
                              partNumber: partNumber,
                              partTitle: part.localizedTitle(currentLang),
                            ),
                          );
                        }
                      },
                    ),
                    _MenuTileData(
                      icon: Icons.menu_book_rounded,
                      color: const Color(0xFF4AA87E),
                      title: t(currentLang, 'read'),
                      available: true,
                      onTap: () => _open(
                        context,
                        title: tv(currentLang, 'readPartN', {'n': partNumber}),
                        child: ReadTab(partNumber: partNumber),
                      ),
                    ),
                    _MenuTileData(
                      icon: Icons.photo_library_outlined,
                      color: AppColors.gold,
                      title: t(currentLang, 'visuals'),
                      available: true,
                      onTap: () => _open(
                        context,
                        title: t(currentLang, 'visuals'),
                        child: VisualsTab(partNumber: partNumber),
                      ),
                    ),
                    _MenuTileData(
                      icon: Icons.style_rounded,
                      color: const Color(0xFF6AAE50),
                      title: t(currentLang, 'flashcards'),
                      available: true,
                      onTap: () => _open(
                        context,
                        title: tv(currentLang, 'flashcardsPartN', {
                          'n': partNumber,
                        }),
                        child: FlashcardsTab(partNumber: partNumber),
                      ),
                    ),
                    _MenuTileData(
                      icon: Icons.quiz_rounded,
                      color: const Color(0xFFE8C040),
                      title: t(currentLang, 'quiz'),
                      available: true,
                      onTap: () => _open(
                        context,
                        title: tv(currentLang, 'quizPartN', {'n': partNumber}),
                        child: QuizTab(partNumber: partNumber),
                      ),
                    ),
                  ];
                  Widget grid({required bool expand}) {
                    return Column(
                      children: [
                        for (var row = 0; row < 3; row++)
                          expand
                              ? Expanded(child: _menuRow(tiles, row))
                              : SizedBox(
                                  height: 108,
                                  child: _menuRow(tiles, row),
                                ),
                      ],
                    );
                  }

                  if (scroll) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: grid(expand: false),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: grid(expand: true),
                  );
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: _PartNavBar(
          partNumber: partNumber,
          hasAccess: hasAccess,
          isLoggedIn: authState.isLoggedIn,
          lang: currentLang,
        ),
      ),
    );
  }

  void _open(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    // PartScreen now lives inside the bottom-tab ShellRoute, which gives it
    // its own nested Navigator so the tabs can persist across tab-local
    // pushes. A plain `Navigator.of(context).push` would resolve to that
    // nested Navigator too, leaving the tabs visible underneath the asset
    // viewer (video/read/slides/...) — but video playback and the other
    // full-screen viewers should still cover the whole screen and hide the
    // tabs. `rootNavigator: true` pushes on the app's root Navigator
    // instead, above AppShell entirely, so the tabs correctly disappear
    // here and reappear when this viewer is popped back to PartScreen.
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute(
        builder: (_) => _AssetViewerScreen(title: title, child: child),
      ),
    );
  }

  String _eraName(String era, String lang) {
    final found = ERAS.where((e) => e.id == era).toList();
    return found.isNotEmpty ? found.first.localizedName(lang) : era;
  }
}

// ── Asset viewer screen ───────────────────────────────────────────────────────

class _AssetViewerScreen extends ConsumerWidget {
  final String title;
  final Widget child;

  const _AssetViewerScreen({required this.title, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        leading: IconButton(
          icon: const BackIcon(size: 20),
          tooltip: t(lang, 'back'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        centerTitle: false,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.only(bottom: bottomSystemInset(context)),
        child: child,
      ),
    );
  }
}

// ── UI components ─────────────────────────────────────────────────────────────

class _MenuTileData {
  final IconData icon;
  final Color color;
  final String title;
  final bool available;
  final bool highlighted;
  final VoidCallback onTap;

  const _MenuTileData({
    required this.icon,
    required this.color,
    required this.title,
    required this.available,
    this.highlighted = false,
    required this.onTap,
  });
}

Widget _menuRow(List<_MenuTileData> tiles, int row) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Expanded(child: _MenuTile(data: tiles[row * 2])),
        const SizedBox(width: 10),
        Expanded(child: _MenuTile(data: tiles[row * 2 + 1])),
      ],
    ),
  );
}

class _MenuTile extends StatelessWidget {
  final _MenuTileData data;
  const _MenuTile({required this.data});

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: data.available ? 1 : 0.45,
      child: Material(
        color: data.highlighted
            ? AppColors.gold.withValues(alpha: 0.16)
            : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: data.available ? data.onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: data.highlighted
                    ? AppColors.gold
                    : AppColors.gold.withValues(alpha: 0.32),
                width: data.highlighted ? 1.6 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  data.available ? data.icon : Icons.lock_outline_rounded,
                  color: data.available ? data.color : AppColors.textReadable,
                  size: 28,
                ),
                const SizedBox(height: 8),
                Text(
                  data.title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Pill ───────────────────────────────────────────────────────────────────────

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  final bool faint;

  const _Pill({required this.label, required this.color, this.faint = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: faint ? 0.08 : 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: faint ? 0.25 : 0.45)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: AppColors.textOn(color),
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

// ── Paywall ───────────────────────────────────────────────────────────────────

class _PaywallScreen extends StatelessWidget {
  final int partNumber;
  final Color eraColor;
  final String partTitle;
  final String lang;

  const _PaywallScreen({
    required this.partNumber,
    required this.eraColor,
    required this.partTitle,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const BackIcon(size: 20),
          tooltip: t(lang, 'back'),
          onPressed: () => safePop(context),
        ),
        title: Text(tv(lang, 'partN', {'n': partNumber})),
        actions: const [ProfileAvatarButton()],
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              32,
              32,
              32,
              32 + bottomSystemInset(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.goldFaded,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    Icons.lock_outline,
                    size: 40,
                    color: AppColors.gold,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  partTitle,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  tv(lang, 'requiresFullAccessBody', {'n': PARTS.length}),
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 14,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                Consumer(
                  builder: (context, ref, _) {
                    final isLoggedIn = ref.watch(authProvider).isLoggedIn;
                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        // push (not go) so the back button returns here instead
                        // of wiping the whole nav stack back to the paywall's
                        // parent — losing wherever the user came from (course
                        // list, a deep link, etc).
                        onPressed: () =>
                            context.push(isLoggedIn ? '/pricing' : '/landing'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.gold,
                          foregroundColor: AppColors.onGold,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          t(lang, 'viewPlans'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => safePop(context),
                  child: Text(
                    t(lang, 'goBack'),
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Part navigation bar ───────────────────────────────────────────────────────

class _PartNavBar extends StatelessWidget {
  final int partNumber;
  final bool hasAccess;
  final bool isLoggedIn;
  final String lang;
  const _PartNavBar({
    required this.partNumber,
    required this.hasAccess,
    required this.isLoggedIn,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final isFreeSample =
        partNumber == AppConstants.kFreePartNumber && !hasAccess;
    final paywall = isLoggedIn ? '/pricing' : '/landing';

    return Container(
      // Audit H10 fix: MediaQuery.padding.bottom alone can report 0 on some
      // Android devices even while the 3-button nav bar still overlaps this
      // bar — bottomSystemInset() is the shared helper with the fallback for
      // exactly that case; every other bottom-inset spot in the app uses it.
      // The shell tab bar already sits in the system inset, so this bar
      // only needs a small gap above those tabs.
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          if (isFreeSample)
            Expanded(
              child: OutlinedButton(
                onPressed: () => context.pushReplacement(paywall),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  side: BorderSide(color: AppColors.gold),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        t(lang, 'getTheFullCourse'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ForwardChevronIcon(size: 14, color: AppColors.gold),
                  ],
                ),
              ),
            )
          else if (partNumber > 1)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () =>
                    context.pushReplacement('/part/${partNumber - 1}'),
                icon: const BackIcon(size: 14),
                label: Text(
                  tv(lang, 'partN', {'n': partNumber - 1}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                  side: BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          if (!isFreeSample && partNumber > 1 && partNumber < PARTS.length)
            const SizedBox(width: 12),
          // On the free part with no access the in-page CTA card already has
          // the "Unlock full access" button — hide the nav bar duplicate.
          if (partNumber < PARTS.length && !isFreeSample)
            Expanded(
              // This button only ever renders when hasAccess is true (the
              // `partNumber == kFreePartNumber && !hasAccess` case is excluded above, and
              // any other locked part already returns _PaywallScreen earlier
              // in build()) — so unlike the locked-content styling this
              // block used to carry, there's no lock/unlock branch to handle
              // here; it's always the plain "continue to next part" button.
              child: ElevatedButton(
                onPressed: () {
                  final nextPart = partNumber + 1;
                  context.pushReplacement('/part/$nextPart');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.onGold,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        tv(lang, 'partN', {'n': partNumber + 1}),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.onGold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ForwardChevronIcon(size: 14, color: AppColors.onGold),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
