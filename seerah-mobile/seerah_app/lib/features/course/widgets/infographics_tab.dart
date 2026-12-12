import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/providers/progress_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/app_strings.dart';

/// Infographic viewer — concise, standard, and bento grid styles per part.
class InfographicsTab extends ConsumerStatefulWidget {
  final int partNumber;
  const InfographicsTab({super.key, required this.partNumber});

  @override
  ConsumerState<InfographicsTab> createState() => _InfographicsTabState();
}

class _InfographicsTabState extends ConsumerState<InfographicsTab> {
  String _style = 'standard';
  bool _trackedOpen = false;
  int _imageKey = 0;
  Timer? _dwellTimer;

  @override
  void dispose() {
    _dwellTimer?.cancel();
    super.dispose();
  }

  /// Mirrors web part-tabs: require 1.5s dwell after the image loads so a
  /// deep-link auto-open doesn't count without actually viewing.
  void _scheduleTrackAfterLoad() {
    if (_trackedOpen) return;
    _dwellTimer?.cancel();
    _dwellTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted || _trackedOpen) return;
      _trackedOpen = true;
      ref
          .read(progressProvider.notifier)
          .trackAssetOpened(widget.partNumber, 'infographic');
    });
  }

  Future<void> _retryImage() async {
    _dwellTimer?.cancel();
    ref.invalidate(infographicsProvider(widget.partNumber));
    await ref.read(infographicsProvider(widget.partNumber).future);
    if (mounted) setState(() => _imageKey++);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final infographicsAsync = ref.watch(
      infographicsProvider(widget.partNumber),
    );

    return infographicsAsync.when(
      loading: () => Center(
        child: CircularProgressIndicator.adaptive(
          valueColor: AlwaysStoppedAnimation(AppColors.gold),
        ),
      ),
      error: (_, __) => _Unavailable(
        onRetry: () => ref.invalidate(infographicsProvider(widget.partNumber)),
        lang: lang,
      ),
      data: (set) {
        if (!set.hasAny) {
          return _Unavailable(lang: lang);
        }

        final styles = <({String id, String label, String? url})>[
          if (set.standard?.isNotEmpty == true)
            (id: 'standard', label: t(lang, 'standard'), url: set.standard),
          if (set.concise?.isNotEmpty == true)
            (id: 'concise', label: t(lang, 'concise'), url: set.concise),
          if (set.bentoGrid?.isNotEmpty == true)
            (id: 'bentoGrid', label: t(lang, 'bentoGrid'), url: set.bentoGrid),
        ];

        // Default to first available style if current selection is missing.
        final active = styles.firstWhere(
          (s) => s.id == _style,
          orElse: () => styles.first,
        );
        if (active.id != _style) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _style = active.id);
          });
        }

        final imageUrl = active.url;
        if (imageUrl == null || imageUrl.isEmpty) {
          return _Unavailable(lang: lang);
        }

        return Column(
          children: [
            if (styles.length > 1)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: styles.map((s) {
                    final selected = s.id == _style;
                    return Expanded(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.gold : Colors.transparent,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              _dwellTimer?.cancel();
                              setState(() => _style = s.id);
                            },
                            borderRadius: BorderRadius.circular(9),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                s.label,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: selected
                                      ? AppColors.onGold
                                      : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pinch_rounded,
                    color: AppColors.textReadable,
                    size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    t(lang, 'pinchToZoom'),
                    style: TextStyle(color: AppColors.textReadable, fontSize: 12),
                  ),
                ],
              ),
            ),
            Expanded(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: CachedNetworkImage(
                    key: ValueKey('infographic-$_imageKey-$_style-$imageUrl'),
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    // 2x screen width leaves headroom for pinch-zoom while
                    // avoiding a full-resolution decode.
                    memCacheWidth:
                        (MediaQuery.sizeOf(context).width *
                                MediaQuery.devicePixelRatioOf(context) *
                                2)
                            .round(),
                    imageBuilder: (ctx, provider) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) _scheduleTrackAfterLoad();
                      });
                      return Image(image: provider, fit: BoxFit.contain);
                    },
                    placeholder: (_, __) => Center(
                      child: CircularProgressIndicator.adaptive(
                        valueColor: AlwaysStoppedAnimation(AppColors.gold),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.image_not_supported_outlined,
                            size: 48,
                            color: AppColors.textReadable,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            t(lang, 'infographicsUnavailable'),
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _retryImage,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: Text(t(lang, 'retry')),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  final VoidCallback? onRetry;
  final String lang;
  const _Unavailable({this.onRetry, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.auto_awesome_mosaic_outlined,
            size: 48,
            color: AppColors.textReadable,
          ),
          const SizedBox(height: 12),
          Text(
            t(lang, 'infographicsUnavailable'),
            style: TextStyle(color: AppColors.textSecondary),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(t(lang, 'retry')),
            ),
          ],
        ],
      ),
    );
  }
}
