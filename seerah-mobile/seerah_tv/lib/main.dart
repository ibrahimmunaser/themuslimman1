import 'package:flutter/material.dart';

import 'screens/tv_home_screen.dart';
import 'services/tv_session_service.dart';
import 'theme/tv_colors.dart';
import 'theme/tv_theme_controller.dart';
import 'widgets/tv_scale_to_fit.dart';

void main() async {
  // Must resolve before the home screen's first build so a previously
  // signed-in session (device-linked or email/password — see
  // tv_auth_service.dart) shows up immediately instead of flashing
  // "Sign In" for one frame.
  WidgetsFlutterBinding.ensureInitialized();
  await TvSessionService.init();
  await TvThemeController.instance.load();
  runApp(const SeerahTvApp());
}

class SeerahTvApp extends StatelessWidget {
  const SeerahTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole app (and therefore every screen's build() method,
    // which reads TvColors.xxx directly rather than through an
    // InheritedWidget) whenever TvThemeScreen calls setTheme — same "repaint
    // everything from one static palette" approach as the phone app's
    // AppColors, just triggered by a ChangeNotifier instead of Riverpod.
    return AnimatedBuilder(
      animation: TvThemeController.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Seerah TV',
          debugShowCheckedModeBanner: false,
          theme: ThemeData.dark(useMaterial3: true).copyWith(
            scaffoldBackgroundColor: TvColors.background,
            colorScheme: ColorScheme.dark(
              surface: TvColors.surface,
              primary: TvColors.gold,
              onPrimary: Colors.black,
            ),
            // The TV app has no soft keyboard / touch ripple expectations — a
            // simple fade works better for remote-driven navigation than the
            // phone app's platform-specific page transitions.
            pageTransitionsTheme: const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
              },
            ),
          ),
          // Real TVs vary in resolution, reported density, and overscan
          // (many crop a margin around the HDMI image entirely). Rather than
          // nudging devicePixelRatio to approximate one density, every screen
          // is designed against one fixed logical canvas that gets scaled —
          // preserving aspect ratio, like a video fitting a differently-shaped
          // screen — to whatever the real display turns out to be, with a
          // safe-area margin baked in so edge content (e.g. the part screen's
          // Back button) never sits where a TV's overscan could crop it.
          // See TvScaleToFit for details.
          builder: (context, child) => TvScaleToFit(child: child!),
          // Keyed on the active theme id so the whole route stack (not just
          // MaterialApp's own chrome) is forced to rebuild from scratch —
          // without this, screens already pushed onto the Navigator (e.g.
          // the part screen) would keep showing stale colors until their
          // own setState happened to fire.
          home: KeyedSubtree(
            key: ValueKey(TvThemeController.instance.themeId),
            child: const TvHomeScreen(),
          ),
        );
      },
    );
  }
}
