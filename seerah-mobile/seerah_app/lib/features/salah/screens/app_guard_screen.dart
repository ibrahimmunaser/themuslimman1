import 'dart:typed_data';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_colors.dart';
import '../utils/quran_l10n.dart';

import '../services/app_guard_service.dart';
import '../state/app_controller.dart';
import '../utils/guard_app_presets.dart';

/// "Choose apps to guard" — lets the user pick which installed apps get
/// covered with the "Allah is calling" screen for 15 minutes after each
/// prayer enters. Android only (see [AppController.guardSupported]).
class AppGuardScreen extends StatefulWidget {
  const AppGuardScreen({super.key});

  @override
  State<AppGuardScreen> createState() => _AppGuardScreenState();
}

class _AppGuardScreenState extends State<AppGuardScreen> {
  late Future<List<GuardableApp>> _appsFuture;
  late Set<String> _selected;
  String _query = '';
  List<GuardableApp> _allApps = const [];

  @override
  void initState() {
    super.initState();
    final controller = context.read<AppController>();
    _selected = controller.guardedPackages.toSet();
    _appsFuture = controller.guardableApps().then((apps) {
      _allApps = apps;
      return apps;
    });
  }

  Future<void> _persist() async {
    await context.read<AppController>().setGuardedPackages(_selected.toList());
  }

  Future<void> _toggle(String package, bool value) async {
    setState(() {
      if (value) {
        _selected.add(package);
      } else {
        _selected.remove(package);
      }
    });
    await _persist();
  }

  Future<void> _applyPreset(Set<String> packages) async {
    setState(() => _selected = packages);
    await _persist();
    if (!mounted) return;
    final count = packages.length;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count == 0
              ? 'Cleared — no apps guarded.'
              : 'Guarding $count app${count == 1 ? '' : 's'}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apps to guard'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(96),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  'Choose which apps to pause at prayer time.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textReadable,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: sl(context, 'Search apps'),
                    hintStyle: TextStyle(color: AppColors.textReadable),
                    prefixIcon: Icon(Icons.search),
                    filled: true,
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v.toLowerCase()),
                ),
              ),
            ],
          ),
        ),
      ),
      body: FutureBuilder<List<GuardableApp>>(
        future: _appsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final apps = (snapshot.data ?? const [])
              .where((a) => a.label.toLowerCase().contains(_query))
              .toList();
          if (snapshot.data == null || snapshot.data!.isEmpty) {
            return const Center(child: Text('No apps found.'));
          }
          return Column(
            children: [
              _PresetBar(
                selectedCount: _selected.length,
                onBlockAllExceptMessaging: () => _applyPreset(
                  GuardAppPresets.everythingExceptPhoneAndMessaging(_allApps),
                ),
                onBlockSocial: () => _applyPreset(
                  GuardAppPresets.socialAndEntertainment(_allApps),
                ),
                onClear: () => _applyPreset({}),
              ),
              const Divider(height: 1),
              Expanded(
                child: apps.isEmpty
                    ? const Center(child: Text('No apps match that search.'))
                    : ListView.builder(
                        itemCount: apps.length,
                        itemBuilder: (context, index) {
                          final app = apps[index];
                          final checked = _selected.contains(app.package);
                          return CheckboxListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            visualDensity: VisualDensity.compact,
                            controlAffinity: ListTileControlAffinity.trailing,
                            secondary: _GuardAppIcon(
                              package: app.package,
                              letter: app.label,
                            ),
                            title: m.Text(
                              app.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            value: checked,
                            onChanged: (_) => _toggle(app.package, !checked),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PresetBar extends StatelessWidget {
  const _PresetBar({
    required this.selectedCount,
    required this.onBlockAllExceptMessaging,
    required this.onBlockSocial,
    required this.onClear,
  });

  final int selectedCount;
  final VoidCallback onBlockAllExceptMessaging;
  final VoidCallback onBlockSocial;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick pick — or tick apps below',
            style: TextStyle(fontSize: 12, color: AppColors.textReadable),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                avatar: const Icon(Icons.public, size: 18),
                label: const Text('Social & entertainment'),
                onPressed: onBlockSocial,
              ),
              ActionChip(
                avatar: const Icon(Icons.block, size: 18),
                label: const Text('All except calls & messages'),
                onPressed: onBlockAllExceptMessaging,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  selectedCount == 1
                      ? '1 app selected'
                      : '$selectedCount apps selected',
                  style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                ),
              ),
              ActionChip(
                avatar: const Icon(Icons.clear_all, size: 18),
                label: const Text('Clear all'),
                onPressed: onClear,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Launcher icon for one installed app. The whole picker row stays
/// tappable; this only paints the picture.
class _GuardAppIcon extends StatefulWidget {
  const _GuardAppIcon({required this.package, required this.letter});

  final String package;
  final String letter;

  @override
  State<_GuardAppIcon> createState() => _GuardAppIconState();
}

class _GuardAppIconState extends State<_GuardAppIcon> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final bytes = await AppGuardService().appIcon(widget.package);
    if (!mounted) return;
    setState(() => _bytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    const size = 36.0;
    final bytes = _bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          gaplessPlayback: true,
          filterQuality: FilterQuality.medium,
        ),
      );
    }
    final trimmed = widget.letter.trim();
    final mark = trimmed.isEmpty ? '?' : trimmed[0].toUpperCase();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: m.Text(
        mark,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
