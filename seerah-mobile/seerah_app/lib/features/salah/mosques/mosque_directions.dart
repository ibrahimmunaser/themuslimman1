import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../utils/localized_format.dart';
import 'nearby_mosque.dart';

enum MosqueNavApp { google, waze, here, petal, automatic }

const _prefKey = 'mosque_nav_app';

/// Opens walking directions in the maps app the person picked.
Future<void> openMosqueDirections(
  BuildContext context,
  NearbyMosque mosque,
  String lang,
) async {
  final prefs = await SharedPreferences.getInstance();
  final saved = prefs.getString(_prefKey);
  if (!context.mounted) return;
  if (saved != null) {
    final app = MosqueNavApp.values.where((item) => item.name == saved);
    if (app.isNotEmpty) {
      final opened = await _launch(app.first, mosque);
      if (opened || !context.mounted) return;
    }
  }
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => _DirectionsSheet(mosque: mosque, lang: lang),
  );
}

Future<bool> _launch(MosqueNavApp app, NearbyMosque mosque) async {
  final lat = mosque.latitude;
  final lng = mosque.longitude;
  final name = Uri.encodeComponent(mosque.titleFor('en'));
  final uri = switch (app) {
    MosqueNavApp.google => Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=walking',
    ),
    MosqueNavApp.waze => Uri.parse(
      'https://waze.com/ul?ll=$lat,$lng&navigate=yes',
    ),
    MosqueNavApp.here => Uri.parse('https://share.here.com/r/$lat,$lng'),
    MosqueNavApp.petal => Uri.parse(
      'https://www.petalmaps.com/?daddr=$lat,$lng&dname=$name',
    ),
    MosqueNavApp.automatic => Uri.parse('geo:$lat,$lng?q=$lat,$lng($name)'),
  };
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    if (app == MosqueNavApp.automatic) {
      return _launch(MosqueNavApp.google, mosque);
    }
    return false;
  }
}

class _DirectionsSheet extends StatefulWidget {
  final NearbyMosque mosque;
  final String lang;

  const _DirectionsSheet({required this.mosque, required this.lang});

  @override
  State<_DirectionsSheet> createState() => _DirectionsSheetState();
}

class _DirectionsSheetState extends State<_DirectionsSheet> {
  var _remember = true;
  var _failed = false;

  Future<void> _pick(MosqueNavApp app) async {
    if (_remember && app != MosqueNavApp.automatic) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefKey, app.name);
    }
    final opened = await _launch(app, widget.mosque);
    if (!mounted) return;
    if (opened) {
      Navigator.pop(context);
      return;
    }
    setState(() => _failed = true);
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final distance = distanceText(lang, widget.mosque.meters);
    final walk = walkText(lang, widget.mosque.walkMinutes);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.mosque.titleFor(lang),
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              '$distance · $walk',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            Text(
              t(lang, 'mosquesWhichApp'),
              style: TextStyle(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _AppChoice(
                  label: 'Google Maps',
                  icon: Icons.map,
                  onTap: () => _pick(MosqueNavApp.google),
                ),
                _AppChoice(
                  label: 'Waze',
                  icon: Icons.navigation,
                  onTap: () => _pick(MosqueNavApp.waze),
                ),
                _AppChoice(
                  label: 'HERE WeGo',
                  icon: Icons.route,
                  onTap: () => _pick(MosqueNavApp.here),
                ),
                _AppChoice(
                  label: 'Petal Maps',
                  icon: Icons.place,
                  onTap: () => _pick(MosqueNavApp.petal),
                ),
                _AppChoice(
                  label: t(lang, 'mosquesAutomatic'),
                  icon: Icons.near_me,
                  onTap: () => _pick(MosqueNavApp.automatic),
                ),
              ],
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _remember,
              activeColor: AppColors.gold,
              title: Text(
                t(lang, 'mosquesRemember'),
                style: TextStyle(color: AppColors.textPrimary),
              ),
              onChanged: (value) => setState(() => _remember = value ?? true),
            ),
            if (_failed)
              Text(
                t(lang, 'mosquesOpenFailed'),
                style: TextStyle(color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class _AppChoice extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _AppChoice({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: ConstrainedBox(
          constraints: const BoxConstraints.tightFor(
            width: 104,
          ).copyWith(minHeight: 78),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: AppColors.gold),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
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
