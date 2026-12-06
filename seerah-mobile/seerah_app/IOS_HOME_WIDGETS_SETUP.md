# iOS home-screen widgets: setup

The seven widgets (Next prayer, Continue reading, Du'a for today, Remember a
loved one, Name of Allah, Daily Seerah, Quick tasbeeh) are written for iOS but
are **switched off in CI** until the steps below are done. Android widgets need
nothing and already ship.

**Status:** the iOS code (`ios/SeerahWidgets/`) and the setup script were
written on a Windows machine. They have **not** been compiled or run on a Mac
or an iPhone. Expect to fix small build errors on the first Mac build.

## How it works

- The Flutter app (`lib/features/home_widgets/`) writes plain text into the
  App Group `group.com.themuslimman.seerah` (keys `hw_*`).
- The WidgetKit extension (`ios/SeerahWidgets/SeerahWidgets.swift`) only shows
  that text. The prayer widget also reads `hw_prayer_json` so its countdown
  and "next prayer" change without the app open.
- Tapping a widget opens `seerahwidget://<kind>`. `Info.plist` registers that
  scheme (and turns off Flutter's own deep-link routing so go_router does not
  also try to read the link). Dart then opens the right screen.

## One-time steps (no Apple approval needed)

1. Apple Developer portal -> Identifiers -> **App Groups**: make sure
   `group.com.themuslimman.seerah` exists (the Screen Time work may already
   have created it).
2. Identifiers -> `com.themuslimman.seerah` -> enable **App Groups** and select
   that group.
3. Identifiers -> add `com.themuslimman.seerah.SeerahWidgets` (App ID), enable
   **App Groups** with the same group.
4. Create an App Store provisioning profile for the widget App ID, and
   regenerate the main `themuslimman_appstore` profile so it includes App Groups.
5. In Codemagic, fetch both profiles and add the widget profile under
   `ios_signing.provisioning_profiles` in `codemagic.yaml`.
6. Set `ENABLE_HOME_WIDGETS: "1"` in `codemagic.yaml`.

## Local test on a Mac

```
cd seerah-mobile/seerah_app
ruby ios/scripts/setup_home_widgets.rb
flutter build ios
```

Open `ios/Runner.xcworkspace`, pick your team for `Runner` and `SeerahWidgets`,
run on a device, then long-press the home screen -> **+** -> The Muslim Man.

Do not commit the changed `project.pbxproj` unless the signing steps above are
done; it would break ordinary builds.

## Known limits

- Widget names and descriptions in the picker are English only (the text
  inside the widgets follows the app language).
- Widgets update when the app is opened or left, and when language, theme or
  progress change. The prayer countdown runs on its own.
