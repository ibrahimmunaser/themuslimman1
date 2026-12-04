import io
p='qa_harness/sweep_main.dart'
s=io.open(p,encoding='utf-8').read()
s=s.replace("""  final salah = await SalahBootstrap.ensure().timeout(
    const Duration(seconds: 30),
  );
  await _pause(1500);
""","""  final salah = await SalahBootstrap.ensure();
  await _pause(1500);
  // A fresh install starts the tour by itself; it is captured as its own
  // set of states below, so close it for every other screen.
  final tour = container.read(appTourProvider.notifier);
  if (container.read(appTourProvider) != null) await tour.finish();
  if (_location == 'set') {
    // New York. Uses the app's own "enter coordinates" path.
    await salah.setManualCoordinates(40.7128, -74.0060, null);
  }
""")
s=s.replace("const _themesArg = String.fromEnvironment('QA_THEMES'); // comma list\n","const _themesArg = String.fromEnvironment('QA_THEMES'); // comma list\nconst _location = String.fromEnvironment('QA_LOCATION', defaultValue: 'set');\n")
s=s.replace("""  final int settleMs;
  const _Target(this.id, {this.route, this.push, this.settleMs = 1400});""","""  final int settleMs;

  /// Tour step to show on top of [route], when this state is a tour step.
  final int? tourStep;
  const _Target(
    this.id, {
    this.route,
    this.push,
    this.settleMs = 1400,
    this.tourStep,
  });""")
s=s.replace("""    // ── First-run and what's-new flows ──""","""    // ── The guided tour, step by step ──
    for (var i = 0; i < kTourSteps.length; i++)
      _Target('tour_step_${i + 1}', route: kTourSteps[i].route, tourStep: i),
    // ── First-run and what's-new flows ──""")
s=s.replace("""        await _settle(target.settleMs);

        final entry""","""        if (target.tourStep != null) {
          await _pause(400);
          tour.start();
          for (var i = 0; i < target.tourStep!; i++) {
            tour.next();
          }
        }
        await _settle(target.settleMs);

        final entry""")
s=s.replace("""        entry['errors'] = List<String>.from(_errors);""","""        if (target.tourStep != null) await tour.finish();
        entry['errors'] = List<String>.from(_errors);""")
s=s.replace("import 'package:seerah_app/l10n/course_langs.dart';\n","import 'package:seerah_app/features/tour/app_tour.dart';\n")
s=s.replace("import 'dart:typed_data';\n","")
io.open(p,'w',encoding='utf-8',newline='\n').write(s)
