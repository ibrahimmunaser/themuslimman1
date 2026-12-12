import 'package:flutter/material.dart' hide Text;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/salah_phrases.dart';
import '../mosques/mosque_directions.dart';
import '../mosques/mosque_search.dart';
import '../mosques/nearby_mosque.dart';
import '../state/app_controller.dart';
import '../utils/localized_format.dart';
import 'manual_location_screen.dart';

/// Mosques around the person's location, nearest first, with walking
/// directions in the maps app they choose.
class MosquesScreen extends StatefulWidget {
  /// Where the mosques come from. Tests hand in their own.
  final MosqueSearch? search;

  const MosquesScreen({super.key, this.search});

  @override
  State<MosquesScreen> createState() => _MosquesScreenState();
}

class _MosquesScreenState extends State<MosquesScreen> {
  late final MosqueSearch _search = widget.search ?? MosqueSearch();
  final _map = MapController();
  List<NearbyMosque>? _mosques;
  Object? _error;
  var _loading = true;
  NearbyMosque? _selected;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final settings = context.read<AppController>().settings;
    if (!settings.hasLocation) {
      setState(() {
        _loading = false;
        _mosques = const [];
        _error = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final found = await _search.nearby(
        settings.latitude!,
        settings.longitude!,
      );
      if (!mounted) return;
      setState(() {
        _mosques = found;
        _loading = false;
        _selected = found.isEmpty ? null : found.first;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = salahLang;
    final controller = context.watch<AppController>();
    final settings = controller.settings;
    final next = controller.nextPrayer;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(t(lang, 'mosquesNearby')),
      ),
      body: !settings.hasLocation
          ? _Message(
              text: t(lang, 'mosquesNeedLocation'),
              action: t(lang, 'mosquesSetLocation'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ManualLocationScreen()),
              ),
            )
          : _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? _Message(
              text: t(lang, 'mosquesFailed'),
              action: t(lang, 'mosquesRetry'),
              onPressed: _load,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text(
                    t(lang, 'mosquesOnMap'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(
                  height: 230,
                  child: FlutterMap(
                    mapController: _map,
                    options: MapOptions(
                      initialCenter: LatLng(
                        settings.latitude!,
                        settings.longitude!,
                      ),
                      initialZoom: 14,
                      backgroundColor: AppColors.background,
                    ),
                    children: [
                      _MapTiles(dark: AppColors.isDark),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(
                              settings.latitude!,
                              settings.longitude!,
                            ),
                            width: 18,
                            height: 18,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.background,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          for (final mosque
                              in _mosques ?? const <NearbyMosque>[])
                            Marker(
                              point: LatLng(mosque.latitude, mosque.longitude),
                              width: 36,
                              height: 36,
                              child: GestureDetector(
                                onTap: () => _focus(mosque),
                                child: Icon(
                                  Icons.mosque,
                                  color: _selected == mosque
                                      ? AppColors.gold
                                      : AppColors.textPrimary,
                                  size: _selected == mosque ? 32 : 26,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (next != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Text(
                      '${t(lang, 'mosquesNext')}: ${translateSalah(lang, next.key.displayName)} ${clockText(lang, next.value)}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                Expanded(
                  child: (_mosques ?? const []).isEmpty
                      ? _Message(text: t(lang, 'mosquesNone'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 24),
                          itemCount: _mosques!.length,
                          separatorBuilder: (_, _) =>
                              Divider(height: 1, color: AppColors.border),
                          itemBuilder: (context, index) {
                            final mosque = _mosques![index];
                            final distance = distanceText(lang, mosque.meters);
                            final walk = walkText(lang, mosque.walkMinutes);
                            final subtitle = mosque.subtitleFor(lang);
                            return ListTile(
                              selected: mosque == _selected,
                              selectedTileColor: AppColors.gold.withValues(
                                alpha: 0.12,
                              ),
                              leading: Icon(
                                Icons.mosque,
                                color: AppColors.gold,
                              ),
                              title: Text(
                                mosque.titleFor(lang),
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                [
                                  if (subtitle != null) subtitle,
                                  walk,
                                ].join(' · '),
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: Text(
                                distance,
                                style: TextStyle(
                                  color: AppColors.gold,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              onTap: () {
                                _focus(mosque);
                                openMosqueDirections(context, mosque, lang);
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  void _focus(NearbyMosque mosque) {
    setState(() => _selected = mosque);
    _map.move(LatLng(mosque.latitude, mosque.longitude), 15);
  }
}

/// OpenStreetMap tiles. Dark themes invert them so the map stays readable
/// without a paid tile key.
class _MapTiles extends StatelessWidget {
  final bool dark;

  const _MapTiles({required this.dark});

  @override
  Widget build(BuildContext context) {
    final tiles = TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.themuslimman.seerah',
    );
    if (!dark) return tiles;
    return ColorFiltered(
      // Invert, then turn the hues half way round so water stays blue and
      // parks stay green: the usual dark-map filter, slightly dimmed.
      colorFilter: const ColorFilter.matrix(<double>[
        0.545, -1.358, -0.137, 0, 242, //
        -0.405, -0.409, -0.137, 0, 242, //
        -0.405, -1.358, 0.813, 0, 242, //
        0, 0, 0, 1, 0, //
      ]),
      child: tiles,
    );
  }
}

class _Message extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onPressed;

  const _Message({required this.text, this.action, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 16,
                height: 1.4,
              ),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onPressed, child: Text(action!)),
            ],
          ],
        ),
      ),
    );
  }
}
