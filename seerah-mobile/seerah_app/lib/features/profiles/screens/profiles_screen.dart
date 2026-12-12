import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/profile_model.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/profiles_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/system_insets.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../l10n/app_strings.dart';
import '../../profile/screens/profile_screen.dart';

// ── Profile picker (Netflix-style) ────────────────────────────────────────────

class ProfilesScreen extends ConsumerStatefulWidget {
  const ProfilesScreen({super.key});

  @override
  ConsumerState<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends ConsumerState<ProfilesScreen> {
  /// When true, tapping a profile opens rename/delete instead of switching.
  bool _managing = false;

  @override
  Widget build(BuildContext context) {
    final profilesAsync = ref.watch(profilesProvider);
    final lang = ref.watch(courseLangProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(
          _managing ? t(lang, 'manageProfiles') : t(lang, 'whosLearning'),
        ),
        actions: [
          // This screen is reached mid-flow from the Account tab's "Learner
          // Profile" row (see profile_screen.dart) and only ever shows the
          // profile picker — it has no sign-out, billing, or settings of its
          // own by design. Without this, a family-plan user who landed here
          // had no obvious way back to Account short of the plain back
          // arrow, which on a full-screen route with no bottom nav visible
          // reads as a dead end (see user report: "no way to sign out when
          // you're in the family section").
          IconButton(
            icon: const Icon(Icons.manage_accounts_outlined),
            tooltip: t(lang, 'accountSettings'),
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
          TextButton(
            onPressed: () => setState(() => _managing = !_managing),
            child: Text(
              _managing ? t(lang, 'done') : t(lang, 'edit'),
              style: TextStyle(
                color: AppColors.goldText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: AppGradientBackground(
        // Audit H10 fix: SafeArea's default bottom inset
        // (MediaQuery.padding.bottom) can report 0 on some Android devices
        // even while the 3-button nav bar still overlaps content — bottom
        // is handled explicitly via bottomSystemInset() in _buildGrid
        // instead, matching every other bottom-inset spot in the app.
        child: SafeArea(
          bottom: false,
          child: profilesAsync.when(
            data: (state) => _buildGrid(state, lang),
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (e, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: AppColors.textReadable,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    t(lang, 'couldNotLoadProfiles'),
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(profilesProvider),
                    child: Text(t(lang, 'retry')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(ProfilesState state, String lang) {
    final profiles = state.profiles;
    final items = [
      ...profiles,
      if (!_managing && state.canAddMore) null, // null = "Add Profile" slot
    ];

    // Tile = 80px avatar + gap + name line + up to two lines of caption.
    // Sized from the text scale so large system fonts never overflow it.
    final scaler = MediaQuery.textScalerOf(context);
    final tileHeight =
        88 + scaler.scale(13) * 1.5 + scaler.scale(11) * 1.5 * 2 + 4;

    return Column(
      children: [
        if (_managing)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
            child: Text(
              t(lang, 'tapProfileToRenameRemove'),
              style: TextStyle(color: AppColors.textReadable, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 24,
              crossAxisSpacing: 16,
              mainAxisExtent: tileHeight,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final profile = items[i];
              if (profile == null) {
                return _AddProfileTile(
                  lang: lang,
                  onTap: () => _showAddDialog(context, ref, lang),
                ).animate().fadeIn(duration: 300.ms, delay: (i * 60).ms);
              }
              return _ProfileTile(
                profile: profile,
                managing: _managing,
                lang: lang,
                onTap: () {
                  if (_managing) {
                    _showEditSheet(context, ref, profile, state, lang);
                  } else {
                    _selectProfile(context, ref, profile);
                  }
                },
                onLongPress: () =>
                    _showEditSheet(context, ref, profile, state, lang),
              ).animate().fadeIn(duration: 300.ms, delay: (i * 60).ms);
            },
          ),
        ),

        SizedBox(height: bottomSystemInset(context)),
      ],
    );
  }

  Future<void> _selectProfile(
    BuildContext context,
    WidgetRef ref,
    ProfileModel profile,
  ) async {
    if (profile.isActive) {
      // Already active — just go back
      if (context.canPop()) {
        context.pop();
      } else {
        context.go('/dashboard');
      }
      return;
    }

    final error = await ref
        .read(profilesProvider.notifier)
        .switchProfile(profile.id);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      return;
    }

    // Refresh progress after switching — reset() (not invalidate()) so the
    // dashboard we're about to pop back to never renders even one frame of
    // the previous profile's progress (see ProgressNotifier.reset doc).
    await ref.read(progressProvider.notifier).reset();

    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/dashboard');
    }
  }

  Future<void> _showAddDialog(
    BuildContext context,
    WidgetRef ref,
    String lang,
  ) async {
    final controller = TextEditingController();
    try {
      await _showAddDialogInner(context, ref, controller, lang);
    } finally {
      controller.dispose();
    }
  }

  Future<void> _showAddDialogInner(
    BuildContext context,
    WidgetRef ref,
    TextEditingController controller,
    String lang,
  ) async {
    String? selectedAvatar = '📖';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(
            t(lang, 'newLearnerProfile'),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Avatar picker
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    [
                      ('📖', 'avatarBook'),
                      ('🌙', 'avatarMoon'),
                      ('⭐', 'avatarStar'),
                      ('🌸', 'avatarFlower'),
                      ('🕌', 'avatarMosque'),
                      ('🦁', 'avatarLion'),
                      ('🌿', 'avatarLeaf'),
                      ('🎯', 'avatarTarget'),
                      ('🏆', 'avatarTrophy'),
                      ('💫', 'avatarSparkle'),
                    ].map((e) {
                      final emoji = e.$1;
                      final labelKey = e.$2;
                      final selected = selectedAvatar == emoji;
                      // A bare GestureDetector+emoji gives VoiceOver/TalkBack no
                      // indication this is a tappable, selectable option — just
                      // the raw glyph's name read once with no "selected" state,
                      // so a screen reader user could not tell which avatar (if
                      // any) was currently chosen before saving the profile.
                      return Semantics(
                        button: true,
                        selected: selected,
                        label: tv(lang, 'avatarLabelSuffix', {
                          'label': t(lang, labelKey),
                        }),
                        child: GestureDetector(
                          onTap: () => setState(() => selectedAvatar = emoji),
                          child: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.gold.withValues(alpha: 0.2)
                                  : AppColors.border.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected
                                    ? AppColors.gold
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Center(
                              child: ExcludeSemantics(
                                child: Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 50,
                style: TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: t(lang, 'learnerName'),
                  hintStyle: TextStyle(color: AppColors.textReadable),
                  filled: true,
                  fillColor: AppColors.border.withValues(alpha: 0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  counterStyle: TextStyle(color: AppColors.textReadable),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(
                t(lang, 'cancel'),
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(
                t(lang, 'add'),
                style: TextStyle(
                  color: AppColors.goldText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final name = controller.text.trim();
    if (name.isEmpty) return;

    final error = await ref
        .read(profilesProvider.notifier)
        .createProfile(name, avatar: selectedAvatar);
    if (error != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    }
  }

  void _showEditSheet(
    BuildContext context,
    WidgetRef ref,
    ProfileModel profile,
    ProfilesState state,
    String lang,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) =>
          _ProfileEditSheet(profile: profile, state: state, lang: lang),
    );
  }
}

// ── Profile tile ──────────────────────────────────────────────────────────────

class _ProfileTile extends StatelessWidget {
  final ProfileModel profile;
  final bool managing;
  final String lang;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _ProfileTile({
    required this.profile,
    required this.managing,
    required this.lang,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: profile.isActive
                        ? AppColors.gold.withValues(alpha: 0.2)
                        : AppColors.border.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: profile.isActive
                          ? AppColors.gold
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: Center(
                    child: profile.avatar != null && profile.avatar!.isNotEmpty
                        ? Text(
                            profile.avatar!,
                            style: const TextStyle(fontSize: 36),
                          )
                        : Text(
                            profile.displayName.isNotEmpty
                                ? profile.displayName[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 32,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                  ),
                ),
                if (managing)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Icon(
                        Icons.edit_rounded,
                        size: 12,
                        color: AppColors.gold,
                      ),
                    ),
                  )
                else if (profile.isActive)
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: AppColors.onGold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              profile.displayName,
              style: TextStyle(
                color: profile.isActive
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: profile.isActive
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            if (profile.partsStudied > 0)
              Text(
                tv(lang, 'nPartsSuffix', {'n': profile.partsStudied}),
                style: TextStyle(color: AppColors.textReadable, fontSize: 11),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _AddProfileTile extends StatelessWidget {
  final VoidCallback onTap;
  final String lang;
  const _AddProfileTile({required this.onTap, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.border.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.border.withValues(alpha: 0.5),
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignInside,
                ),
              ),
              child: Center(
                child: Icon(
                  Icons.add_rounded,
                  color: AppColors.textReadable,
                  size: 32,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t(lang, 'addProfile'),
              style: TextStyle(color: AppColors.textReadable, fontSize: 13),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Edit bottom sheet ─────────────────────────────────────────────────────────

class _ProfileEditSheet extends ConsumerStatefulWidget {
  final ProfileModel profile;
  final ProfilesState state;
  final String lang;
  const _ProfileEditSheet({
    required this.profile,
    required this.state,
    required this.lang,
  });

  @override
  ConsumerState<_ProfileEditSheet> createState() => _ProfileEditSheetState();
}

class _ProfileEditSheetState extends ConsumerState<_ProfileEditSheet> {
  late final TextEditingController _nameCtrl;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.profile.displayName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final canDelete =
        !widget.profile.isDefault && widget.state.profiles.length > 1;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      // The keyboard covers the nav bar, so only one of those insets is
      // applied. Adding both inside a short sheet pushed the name field
      // into the yellow overflow stripe.
      padding: EdgeInsets.only(
        bottom: keyboard > 0 ? keyboard : bottomSystemInset(context),
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            t(lang, 'editProfile'),
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _nameCtrl,
            maxLength: 50,
            style: TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              labelText: t(lang, 'name'),
              labelStyle: TextStyle(color: AppColors.textReadable),
              filled: true,
              fillColor: AppColors.border.withValues(alpha: 0.2),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              counterStyle: TextStyle(color: AppColors.textReadable),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: CircularProgressIndicator.adaptive(strokeWidth: 2),
              ),
            )
          else ...[
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.onGold,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _save,
                child: Text(
                  t(lang, 'save'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            if (canDelete) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _confirmDelete,
                  child: Text(t(lang, 'deleteProfile')),
                ),
              ),
            ],
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    setState(() => _loading = true);
    final error = await ref
        .read(profilesProvider.notifier)
        .renameProfile(widget.profile.id, name);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _confirmDelete() async {
    final lang = widget.lang;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: Text(
          t(lang, 'deleteProfileQuestion'),
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: Text(
          tv(lang, 'deleteProfileWarning', {
            'name': widget.profile.displayName,
          }),
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              t(lang, 'cancel'),
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              t(lang, 'deleteProfile'),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _loading = true);
    final error = await ref
        .read(profilesProvider.notifier)
        .deleteProfile(widget.profile.id);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
    } else {
      Navigator.pop(context);
    }
  }
}
