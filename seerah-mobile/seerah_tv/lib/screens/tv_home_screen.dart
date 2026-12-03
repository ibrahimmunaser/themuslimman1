import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/tv_course_data.dart';
import '../services/tv_auth_service.dart';
import '../services/tv_session_service.dart';
import '../theme/tv_colors.dart';
import '../widgets/tv_focus_card.dart';
import '../widgets/tv_nav_chip.dart';
import 'tv_link_code_screen.dart';
import 'tv_part_screen.dart';
import 'tv_theme_screen.dart';

/// The TV app's "10-foot UI" home screen: a Netflix/YouTube-TV-style grid of
/// all 100 course parts, grouped into the real 8 eras (see
/// data/tv_course_data.dart), navigable entirely with a D-pad.
class TvHomeScreen extends StatelessWidget {
  const TvHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final eraGroups = getTvEraGroups();
    bool firstCardAssigned = false;

    return Scaffold(
      backgroundColor: TvColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Header()),
            for (final group in eraGroups) ...[
              SliverToBoxAdapter(child: _EraHeader(era: group['era'] as TvEra)),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(48, 0, 48, 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 340,
                    mainAxisSpacing: 28,
                    crossAxisSpacing: 28,
                    childAspectRatio: 16 / 10,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final parts = group['parts'] as List<TvPart>;
                    final part = parts[index];
                    // Exactly one card across the whole scrollable screen
                    // gets autofocus — the very first part overall, not
                    // the first part of every era's grid.
                    final isFirstCardOverall = !firstCardAssigned;
                    if (isFirstCardOverall) firstCardAssigned = true;
                    return TvFocusCard(
                      autofocus: isFirstCardOverall,
                      onSelect: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TvPartScreen(part: part),
                          ),
                        );
                      },
                      child: _PartCard(part: part),
                    );
                  }, childCount: (group['parts'] as List).length),
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 48)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatefulWidget {
  @override
  State<_Header> createState() => _HeaderState();
}

class _HeaderState extends State<_Header> {
  /// Tapping this when signed out opens the sign-in flow (via
  /// tv_link_code_screen.dart); when signed in, it signs this TV out right
  /// away — a single confirm-free action that fits a 10-foot UI better
  /// than a nested confirmation dialog, and is easily undone (sign in
  /// again) if tapped by mistake.
  Future<void> _onAccountSelect() async {
    if (TvSessionService.isSignedIn) {
      await TvAuthService.signOut();
      if (mounted) setState(() {});
      return;
    }
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const TvLinkCodeScreen()));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = TvSessionService.isSignedIn;
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 32, 48, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Home is the root screen — there's no previous screen for a
              // remote's BACK key to return to, so (unlike the part screen's
              // Back button, which pops a real route) this exits the app
              // outright. Still placed in the same on-screen spot so the
              // "10-foot UI" affordance is consistent wherever you are in
              // the app.
              TvFocusCard(
                onSelect: () => SystemNavigator.pop(),
                child: const TvNavChip(icon: Icons.exit_to_app, label: 'Exit'),
              ),
              const SizedBox(width: 16),
              TvFocusCard(
                onSelect: _onAccountSelect,
                child: TvNavChip(
                  icon: signedIn ? Icons.account_circle : Icons.login,
                  label: signedIn
                      ? (TvSessionService.fullName ?? 'Sign Out')
                      : 'Sign In',
                ),
              ),
              const SizedBox(width: 16),
              TvFocusCard(
                onSelect: () => Navigator.of(
                  context,
                ).push(MaterialPageRoute(builder: (_) => const TvThemeScreen())),
                child: TvNavChip(icon: Icons.palette_outlined, label: 'Theme'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'THE MUSLIM MAN',
            style: TextStyle(
              color: TvColors.gold,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'The Seerah Course',
            style: TextStyle(
              color: TvColors.textPrimary,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'The life of Prophet Muhammad ﷺ, in order — 100 parts.',
            style: TextStyle(color: TvColors.textSecondary, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

/// Section header for one era — the same grouping the phone app's course
/// screen shows (see course_screen.dart's _EraSection), simplified for TV:
/// no expand/collapse since there's no touch/tap gesture to drive it, just
/// a static label + accent dot + part count above that era's grid.
class _EraHeader extends StatelessWidget {
  final TvEra era;
  const _EraHeader({required this.era});

  @override
  Widget build(BuildContext context) {
    final accent = TvColors.forEra(era.id);
    final count = getPartsByEra(era.id).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 24, 48, 16),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Text(
            era.name,
            style: TextStyle(
              color: TvColors.textPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '$count part${count == 1 ? '' : 's'}',
            style: TextStyle(color: TvColors.textMuted, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _PartCard extends StatelessWidget {
  final TvPart part;
  const _PartCard({required this.part});

  @override
  Widget build(BuildContext context) {
    final accent = TvColors.forEra(part.era);
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: TvColors.card,
          border: Border.all(color: TvColors.border),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'PART ${part.partNumber}',
                  style: TextStyle(
                    color: accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: TvColors.textPrimary,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  part.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: TvColors.textMuted,
                    fontSize: 13,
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
