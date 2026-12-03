import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Every screen in this app is designed against one fixed logical canvas
/// (1280x720 — the long-standing "10-foot UI" baseline) rather than reacting
/// to whatever `devicePixelRatio`/resolution a given TV reports. Real TVs
/// vary wildly: different panel resolutions (720p/1080p/4K), different
/// reported densities, and — critically — overscan, where the TV itself
/// crops a margin around the HDMI input (a button sitting right at x=0 can
/// be physically invisible on a TV with overscan enabled, even though it
/// renders fine in an emulator or a non-overscanned display).
///
/// [TvScaleToFit] solves both problems in one place:
///  1. It letterboxes/pillarboxes the fixed [designSize] canvas to fit
///     whatever real screen it's given (preserving aspect ratio, so nothing
///     stretches or distorts on unusual TV aspect ratios), the same way a
///     video player fits a video into a differently-shaped viewport.
///  2. It insets that canvas by [safeMargin] before any screen content is
///     laid out, so edge-hugging UI (like a part screen's Back button)
///     always sits inside the conventional TV "title-safe" zone instead of
///     right against the physical edge.
///
/// Because every screen now always receives exactly [designSize] minus
/// [safeMargin] of logical space, no screen needs device-specific layout
/// logic of its own.
class TvScaleToFit extends StatelessWidget {
  final Widget child;
  final Size designSize;
  final EdgeInsets safeMargin;

  const TvScaleToFit({
    super.key,
    required this.child,
    this.designSize = const Size(1280, 720),
    // ~5% on each side is the standard TV "title-safe" guidance.
    this.safeMargin = const EdgeInsets.symmetric(horizontal: 64, vertical: 36),
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : designSize.width;
        final availableHeight = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : designSize.height;
        final scale = math.min(
          availableWidth / designSize.width,
          availableHeight / designSize.height,
        );

        return Container(
          color: Colors.black,
          alignment: Alignment.center,
          child: SizedBox(
            width: designSize.width * scale,
            height: designSize.height * scale,
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: designSize.width,
                height: designSize.height,
                child: MediaQuery(
                  // Every descendant now sees a consistent logical canvas
                  // size regardless of the real device's reported size, so
                  // nothing downstream needs to special-case TV hardware.
                  data: MediaQuery.of(context).copyWith(
                    size: designSize,
                    devicePixelRatio: 1,
                    textScaler: TextScaler.noScaling,
                  ),
                  child: Padding(padding: safeMargin, child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
