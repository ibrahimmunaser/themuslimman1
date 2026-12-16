import 'dua.dart';
import 'prayer_alert_mode.dart';
import 'salah_prayer.dart';

/// copyWith sentinel: leave [PrayerSettings.duaCustomMinuteOfDay] unchanged.
const _keep = Object();

/// Supported calculation methods (app-level, mapped to adhan_dart in the
/// prayer time service).
///
/// Only mainstream Sunni conventions are exposed. Sect-specific methods
/// (Jafari / Ithna-Ashari / Qum / Tehran, Ahmadiyya, etc.) are intentionally
/// excluded and must not be added to this list.
enum CalculationMethodOption {
  isna('North America (ISNA)'),
  muslimWorldLeague('Muslim World League'),
  ummAlQura('Umm al-Qura (Makkah)'),
  karachi('Karachi (Univ. of Islamic Sciences)'),
  egyptian('Egyptian General Authority'),
  diyanet('Diyanet (Turkiye)'),
  jakim('JAKIM (Malaysia)'),
  muis('MUIS (Singapore)'),
  kemenag('Kemenag (Indonesia)'),
  tunisia('Tunisia Ministry of Religious Affairs'),
  algeria('Algeria Ministry of Religious Affairs'),
  russia('Spiritual Administration of Muslims of Russia'),
  dubai('Dubai (UAE)'),
  france('France (Musulmans de France)'),
  jordan('Jordan (Ministry of Awqaf)'),
  kuwait('Kuwait'),
  moonsightingCommittee('Moonsighting Committee'),
  morocco('Morocco (Ministry of Awqaf)'),
  portugal('Portugal (Lisbon)'),
  qatar('Qatar'),
  custom('Custom Sunni Angles');

  final String displayName;

  const CalculationMethodOption(this.displayName);
}

/// Asr juristic method.
enum AsrMethod {
  standard("Standard (Shafi'i, Maliki, Hanbali)"),
  hanafi('Hanafi');

  final String displayName;

  const AsrMethod(this.displayName);
}

/// Rule for Fajr/Isha at high latitudes where twilight may persist.
enum HighLatitudeRuleOption {
  middleOfTheNight('Middle of the night'),
  seventhOfTheNight('One seventh of the night'),
  twilightAngle('Twilight angle');

  final String displayName;

  const HighLatitudeRuleOption(this.displayName);
}

/// Smallest and largest multiplier for Quran Arabic and translation text.
/// 1 is the size the reader was designed with.
const quranTextScaleMin = 0.8;
const quranTextScaleMax = 1.6;

/// Snaps [value] onto a tenth between [quranTextScaleMin] and
/// [quranTextScaleMax]. A missing or broken save comes back as 1.
double clampQuranTextScale(double value) {
  if (value.isNaN || value.isInfinite) return 1;
  final stepped = (value * 10).round() / 10;
  return stepped.clamp(quranTextScaleMin, quranTextScaleMax).toDouble();
}

/// Arabic typeface used for Quran verse text (Full Quran reader + Surah
/// reader + verse popups). Purely cosmetic — never affects verse content.
enum QuranFontOption {
  amiriQuran('Amiri Quran', 'Traditional Uthmani mushaf calligraphy'),
  scheherazadeNew('Scheherazade New', 'Classic Naskh style, very readable'),
  lateef('Lateef', 'Simpler, more modern Naskh');

  final String displayName;
  final String description;

  const QuranFontOption(this.displayName, this.description);

  /// Quran-string key for [description]. Font names stay as printed.
  String get descriptionKey => switch (this) {
    QuranFontOption.amiriQuran => 'fontAmiri',
    QuranFontOption.scheherazadeNew => 'fontScheherazade',
    QuranFontOption.lateef => 'fontLateef',
  };
}

/// Athan (call to prayer) recording played on the full-screen prayer call
/// UI — see [PrayerSettings.athanEnabled]. Each has a distinct reciter and
/// license; both are bundled in the app, so switching is instant and works
/// offline.
enum AthanSound {
  cambridge(
    'Adhan 1',
    'assets/audio/athan_cambridge.mp3',
    'Cambridge Central Mosque',
  ),
  wikimediaCc0(
    'Adhan 2',
    'assets/audio/athan.mp3',
    'Public domain (CC0), via Wikimedia Commons',
  ),
  aaqibAzeez(
    'Adhan 3',
    'assets/audio/athan_aaqib_azeez.mp3',
    'Aaqib Azeez — CC BY-SA 4.0, via Wikimedia Commons',
  ),
  adhan3('Adhan 4', 'assets/audio/athan_3.mp3', 'Bundled recording');

  final String displayName;
  final String assetPath;

  /// Shown under the option in the picker, to satisfy the CC BY-SA 4.0
  /// attribution requirement for [aaqibAzeez].
  final String attribution;

  const AthanSound(this.displayName, this.assetPath, this.attribution);

  static AthanSound fromName(String? name) {
    // Legacy key from when this slot was the Mmanga Muharram YouTube track.
    if (name == 'mmangaMuharram') return AthanSound.adhan3;
    for (final v in AthanSound.values) {
      if (v.name == name) return v;
    }
    return AthanSound.cambridge;
  }
}

/// How the location was chosen.
enum LocationSource {
  device('Device location'),
  manualCity('Manual city'),
  manualCoordinates('Manual coordinates');

  final String displayName;

  const LocationSource(this.displayName);
}

/// All user-configurable prayer calculation and reminder settings.
class PrayerSettings {
  final double? latitude;
  final double? longitude;

  /// Human-readable label for the location (city name or "lat, lng").
  final String? locationLabel;
  final LocationSource locationSource;

  /// IANA timezone identifier, e.g. "America/New_York".
  final String? timezone;

  final CalculationMethodOption calculationMethod;

  /// True once the person picks a method in Settings. Choosing a city clears
  /// it, so the new place's method is used.
  final bool calculationMethodChosenManually;

  final AsrMethod asrMethod;

  /// True once the person picks an Asr method in Settings. Choosing a city
  /// clears it.
  final bool asrMethodChosenManually;

  final HighLatitudeRuleOption highLatitudeRule;

  /// True once the person picks a high-latitude rule in Settings. Choosing a
  /// city clears it.
  final bool highLatitudeRuleChosenManually;

  /// Custom angles, used only when [calculationMethod] is custom.
  final double customFajrAngle;
  final double customIshaAngle;

  /// Manual minute offsets per prayer, e.g. {fajr: 2, asr: -1}.
  final Map<SalahPrayer, int> manualAdjustments;

  final bool notificationsEnabled;

  /// Whether the full-screen "incoming call" presentation (the in-app
  /// Answer/Decline screen, plus the Android full-screen-intent/direct-launch
  /// takeover that leads to it) is shown when a prayer enters. When false,
  /// the ordinary prayer notification still fires exactly as before — only
  /// the full-screen takeover is suppressed; Pray Now / Decline remain
  /// available as actions on that notification.
  final bool callScreenEnabled;

  /// When true, Answer and Decline stay locked until three long
  /// vibrations have finished. Off by default. Only matters while a
  /// full-screen reminder is showing.
  final bool pauseBeforeDismissing;

  /// Whether the Athan (call to prayer) audio plays on the full-screen
  /// "incoming call" presentation. On by default; only effective while
  /// [callScreenEnabled] is also on — there is no call screen to play it
  /// over otherwise. Purely an in-app playback (via audioplayers), never a
  /// system notification sound, so it only sounds while that screen is
  /// actually on screen.
  final bool athanEnabled;

  /// Which bundled Athan recording to play. Only effective while
  /// [athanEnabled] (and [callScreenEnabled]) are also on.
  final AthanSound athanSound;

  /// Set once after the Cambridge recording became the default. Phones
  /// still on the old default recording move to the Cambridge one once.
  /// Choosing another recording after that stays chosen.
  final bool cambridgeDefaultApplied;

  /// Opt-in gentle notifications when the Duha window opens / the last third
  /// of the night begins. Off by default; plain notifications only — never
  /// the call screen, snooze or follow-ups. Only effective while
  /// [notificationsEnabled] is on.
  final bool duhaReminderEnabled;
  final bool qiyamReminderEnabled;

  /// Opt-in "du'a for loved ones" reminders (the righteous-child reminder).
  /// Off until the first-run setup turns it on, and only when notifications
  /// were allowed there (see [AppController.applyDuaDefaultsFromPermissions]).
  /// Each entry in [duaTimes] fires once a day. Tapping a
  /// reminder opens a calm timed card that stays up for [duaCardSeconds].
  /// Only effective while [notificationsEnabled] is on.
  final bool duaReminderEnabled;

  /// Every daily du'a time the person has added. Empty means no reminder.
  final List<DuaTime> duaTimes;

  /// Kept so older saved settings still load.
  final List<DuaWindow> duaWindows;

  /// Whether the du'a reminder opens automatically as a full-screen card
  /// (like the prayer call screen) instead of a plain notification the user
  /// must tap. Off by default (the first-run setup turns it on only when
  /// "Display over other apps" was allowed) — a plain top-of-screen
  /// notification is the
  /// default presentation. Only effective while [duaReminderEnabled] (and
  /// [notificationsEnabled]) are on.
  final bool duaFullScreenEnabled;

  /// Opt-in reminders to make du'a for yourself. Off until the person turns
  /// them on. Each entry in [myselfTimes] fires once a day, the same way as
  /// [duaTimes]. Only effective while [notificationsEnabled] is on.
  final bool myselfReminderEnabled;

  /// Every daily "du'a for yourself" time. Empty means no reminder.
  final List<DuaTime> myselfTimes;

  /// Whether that reminder opens the du'a on its own, like the prayer call
  /// screen. Off by default. Only effective while [myselfReminderEnabled]
  /// and [notificationsEnabled] are on.
  final bool myselfFullScreenEnabled;

  /// Opt-in reminders for one du'a from the individual list. Separate from
  /// [myselfReminderEnabled], which opens the guided du'a.
  final bool individualDuaReminderEnabled;

  /// Every daily time for an individual du'a. Empty means no reminder.
  final List<DuaTime> individualDuaTimes;

  /// Whether that reminder opens the du'a on its own.
  final bool individualDuaFullScreenEnabled;

  /// How long the du'a card stays up: 30 or 60 seconds.
  final int duaCardSeconds;

  /// What the du'a card shows: the suggested du'as (default) or just the
  /// loved one's name, to make du'a in one's own words. Display only —
  /// never affects scheduling, timing or rotation.
  final DuaDisplayMode duaDisplayMode;

  /// Whether the phone gently vibrates, in time with the pulsing heart, for
  /// the first few seconds the du'a card is open. On by default.
  final bool duaVibrationEnabled;

  /// Whether the du'a card shows the Ameen button. Off, the card stays
  /// until each person's time is finished.
  final bool duaAmeenEnabled;

  /// Per-prayer alert chosen from the row symbol. This is the only choice
  /// that decides how a prayer alerts. Duha and Qiyam use the same six
  /// modes as the five prayers.
  final Map<String, PrayerAlertMode> prayerAlerts;

  /// Set once the old Full-screen / Athan / Duha / Qiyam switches have been
  /// copied into [prayerAlerts]. After that those switches are not read.
  final bool alertsMigrated;

  /// Snooze duration in minutes.
  final int snoozeMinutes;

  /// Displayed Hijri date offset in days (-2..+2) to match the local
  /// moon-sighting authority. Display only — never affects salah times.
  final int hijriAdjustmentDays;

  /// While on, the five prayers, their follow-ups, Duha, Qiyam, and the
  /// prayer-time app lock are not scheduled. Du'a reminders stay. The
  /// choice is kept here so turning it off brings the same reminders back.
  /// Nothing else in these settings changes.
  final bool periodMode;

  /// Arabic typeface for Quran verse text. Display only.
  final QuranFontOption quranFont;

  /// Multiplier for the Arabic in the Quran readers. Display only.
  final double quranArabicScale;

  /// Multiplier for the translation under that Arabic. Display only.
  final double quranTranslationScale;

  const PrayerSettings({
    this.latitude,
    this.longitude,
    this.locationLabel,
    this.locationSource = LocationSource.device,
    this.timezone,
    this.calculationMethod = CalculationMethodOption.isna,
    this.calculationMethodChosenManually = false,
    this.asrMethod = AsrMethod.standard,
    this.asrMethodChosenManually = false,
    this.highLatitudeRule = HighLatitudeRuleOption.middleOfTheNight,
    this.highLatitudeRuleChosenManually = false,
    this.customFajrAngle = 18.0,
    this.customIshaAngle = 17.0,
    this.manualAdjustments = const {},
    this.notificationsEnabled = true,
    this.callScreenEnabled = true,
    this.pauseBeforeDismissing = false,
    this.athanEnabled = true,
    this.athanSound = AthanSound.cambridge,
    this.cambridgeDefaultApplied = false,
    this.duhaReminderEnabled = false,
    this.qiyamReminderEnabled = false,
    this.duaReminderEnabled = false,
    this.duaTimes = const [DuaTime.before()],
    this.duaWindows = const [DuaWindow.beforeMaghrib],
    this.duaFullScreenEnabled = false,
    this.myselfReminderEnabled = false,
    this.myselfTimes = const [DuaTime.before()],
    this.myselfFullScreenEnabled = false,
    this.individualDuaReminderEnabled = false,
    this.individualDuaTimes = const [DuaTime.before()],
    this.individualDuaFullScreenEnabled = false,
    this.duaCardSeconds = 30,
    this.duaDisplayMode = DuaDisplayMode.suggested,
    this.duaVibrationEnabled = true,
    this.duaAmeenEnabled = true,
    this.prayerAlerts = const {},
    this.alertsMigrated = false,
    this.snoozeMinutes = 10,
    this.hijriAdjustmentDays = 0,
    this.periodMode = false,
    this.quranFont = QuranFontOption.scheherazadeNew,
    this.quranArabicScale = 1,
    this.quranTranslationScale = 1,
  });

  bool get hasLocation => latitude != null && longitude != null;

  DuaTime? get _firstBefore {
    for (final time in duaTimes) {
      if (!time.isClock) return time;
    }
    return null;
  }

  /// Minutes on the first "before a prayer" row. Tests and older callers
  /// still read this; the full list is [duaTimes].
  int get duaLeadMinutes => _firstBefore?.leadMinutes ?? 40;

  DuaAnchor get duaAnchor => _firstBefore?.anchor ?? DuaAnchor.maghrib;

  bool get duaBeforeEnabled => _firstBefore != null;

  int? get duaCustomMinuteOfDay {
    for (final time in duaTimes) {
      if (time.isClock) return time.minuteOfDay;
    }
    return null;
  }

  int adjustmentFor(SalahPrayer prayer) => manualAdjustments[prayer] ?? 0;

  static const alertKeys = [
    'fajr',
    'dhuhr',
    'asr',
    'maghrib',
    'isha',
    'duha',
    'qiyam',
  ];

  /// True when any row, including Duha or Qiyam, is a full-screen choice.
  bool get hasFullScreenAlert =>
      alertKeys.any((key) => alertFor(key).usesFullScreen);

  /// Alert for one of the five prayers, or for `duha` / `qiyam`.
  ///
  /// A saved row wins. A missing key still follows the old switches so a
  /// settings object that has not been through [migrateAlerts] — including
  /// tests — keeps the previous behavior. The app migrates on launch.
  PrayerAlertMode alertFor(String key) {
    final chosen = prayerAlerts[key];
    if (chosen != null) return chosen;
    return _legacyAlert(key);
  }

  PrayerAlertMode _legacyAlert(String key) {
    if (!notificationsEnabled) return PrayerAlertMode.silent;
    if (key == 'duha') {
      return duhaReminderEnabled
          ? PrayerAlertMode.beep
          : PrayerAlertMode.silent;
    }
    if (key == 'qiyam') {
      return qiyamReminderEnabled
          ? PrayerAlertMode.beep
          : PrayerAlertMode.silent;
    }
    if (callScreenEnabled && athanEnabled) {
      return PrayerAlertMode.fullScreenAthan;
    }
    if (callScreenEnabled) return PrayerAlertMode.fullScreenVibrate;
    return PrayerAlertMode.beep;
  }

  /// Copies the old switches into [prayerAlerts] once. A row the person
  /// already tapped is left as they set it. Afterwards the switches are
  /// not consulted, and reminders are allowed again so a later row change
  /// can schedule. Prayers that were off stay Silent.
  PrayerSettings migrateAlerts() {
    if (alertsMigrated) return this;
    final next = Map<String, PrayerAlertMode>.from(prayerAlerts);
    for (final key in alertKeys) {
      next.putIfAbsent(key, () => _legacyAlert(key));
    }
    return copyWith(
      prayerAlerts: next,
      alertsMigrated: true,
      notificationsEnabled: true,
    );
  }

  /// Moves a phone that still has the old default recording onto the
  /// Cambridge recording, once. A recording someone picks after that
  /// stays chosen.
  PrayerSettings applyCambridgeDefault() {
    if (cambridgeDefaultApplied) return this;
    return copyWith(
      athanSound: athanSound == AthanSound.wikimediaCc0
          ? AthanSound.cambridge
          : athanSound,
      cambridgeDefaultApplied: true,
    );
  }

  /// One prayer's alert set to [mode].
  PrayerSettings withAlert(String key, PrayerAlertMode mode) {
    final next = Map<String, PrayerAlertMode>.from(prayerAlerts);
    next[key] = mode;
    return copyWith(prayerAlerts: next);
  }

  PrayerSettings withCycledAlert(String key) {
    final next = Map<String, PrayerAlertMode>.from(prayerAlerts);
    next[key] = alertFor(key).next;
    return copyWith(prayerAlerts: next);
  }

  List<DuaTime> _nextDuaTimes({
    required List<DuaTime>? replacement,
    required int? leadMinutes,
    required DuaAnchor? anchor,
    required bool? beforeEnabled,
    required Object? customMinute,
  }) {
    if (replacement != null) return uniqueDuaTimes(replacement);
    final touchesBefore =
        leadMinutes != null || anchor != null || beforeEnabled != null;
    final touchesClock = !identical(customMinute, _keep);
    if (!touchesBefore && !touchesClock) return duaTimes;

    final next = [...duaTimes];
    if (beforeEnabled == false) {
      next.removeWhere((time) => !time.isClock);
    } else if (touchesBefore) {
      final index = next.indexWhere((time) => !time.isClock);
      final current = index < 0 ? const DuaTime.before() : next[index];
      final updated = current.copyWith(minutes: leadMinutes, anchor: anchor);
      if (index < 0) {
        next.insert(0, updated);
      } else {
        next[index] = updated;
      }
    }
    if (touchesClock) {
      final minute = customMinute as int?;
      final index = next.indexWhere((time) => time.isClock);
      if (minute == null) {
        if (index >= 0) next.removeAt(index);
      } else if (index < 0) {
        next.add(DuaTime.clock(minute));
      } else {
        next[index] = DuaTime.clock(minute);
      }
    }
    return next;
  }

  PrayerSettings copyWith({
    double? latitude,
    double? longitude,
    String? locationLabel,
    LocationSource? locationSource,
    String? timezone,
    CalculationMethodOption? calculationMethod,
    bool? calculationMethodChosenManually,
    AsrMethod? asrMethod,
    bool? asrMethodChosenManually,
    HighLatitudeRuleOption? highLatitudeRule,
    bool? highLatitudeRuleChosenManually,
    double? customFajrAngle,
    double? customIshaAngle,
    Map<SalahPrayer, int>? manualAdjustments,
    bool? notificationsEnabled,
    bool? callScreenEnabled,
    bool? pauseBeforeDismissing,
    bool? athanEnabled,
    AthanSound? athanSound,
    bool? cambridgeDefaultApplied,
    bool? duhaReminderEnabled,
    bool? qiyamReminderEnabled,
    bool? duaReminderEnabled,
    List<DuaTime>? duaTimes,
    int? duaLeadMinutes,
    DuaAnchor? duaAnchor,
    bool? duaBeforeEnabled,
    Object? duaCustomMinuteOfDay = _keep,
    List<DuaWindow>? duaWindows,
    bool? duaFullScreenEnabled,
    bool? myselfReminderEnabled,
    List<DuaTime>? myselfTimes,
    bool? myselfFullScreenEnabled,
    bool? individualDuaReminderEnabled,
    List<DuaTime>? individualDuaTimes,
    bool? individualDuaFullScreenEnabled,
    int? duaCardSeconds,
    DuaDisplayMode? duaDisplayMode,
    bool? duaVibrationEnabled,
    bool? duaAmeenEnabled,
    Map<String, PrayerAlertMode>? prayerAlerts,
    bool? alertsMigrated,
    int? snoozeMinutes,
    int? hijriAdjustmentDays,
    bool? periodMode,
    QuranFontOption? quranFont,
    double? quranArabicScale,
    double? quranTranslationScale,
  }) {
    return PrayerSettings(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      locationLabel: locationLabel ?? this.locationLabel,
      locationSource: locationSource ?? this.locationSource,
      timezone: timezone ?? this.timezone,
      calculationMethod: calculationMethod ?? this.calculationMethod,
      calculationMethodChosenManually:
          calculationMethodChosenManually ??
          this.calculationMethodChosenManually,
      asrMethod: asrMethod ?? this.asrMethod,
      asrMethodChosenManually:
          asrMethodChosenManually ?? this.asrMethodChosenManually,
      highLatitudeRule: highLatitudeRule ?? this.highLatitudeRule,
      highLatitudeRuleChosenManually:
          highLatitudeRuleChosenManually ?? this.highLatitudeRuleChosenManually,
      customFajrAngle: customFajrAngle ?? this.customFajrAngle,
      customIshaAngle: customIshaAngle ?? this.customIshaAngle,
      manualAdjustments: manualAdjustments ?? this.manualAdjustments,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      callScreenEnabled: callScreenEnabled ?? this.callScreenEnabled,
      pauseBeforeDismissing:
          pauseBeforeDismissing ?? this.pauseBeforeDismissing,
      athanEnabled: athanEnabled ?? this.athanEnabled,
      athanSound: athanSound ?? this.athanSound,
      cambridgeDefaultApplied:
          cambridgeDefaultApplied ?? this.cambridgeDefaultApplied,
      duhaReminderEnabled: duhaReminderEnabled ?? this.duhaReminderEnabled,
      qiyamReminderEnabled: qiyamReminderEnabled ?? this.qiyamReminderEnabled,
      duaReminderEnabled: duaReminderEnabled ?? this.duaReminderEnabled,
      duaTimes: _nextDuaTimes(
        replacement: duaTimes,
        leadMinutes: duaLeadMinutes,
        anchor: duaAnchor,
        beforeEnabled: duaBeforeEnabled,
        customMinute: duaCustomMinuteOfDay,
      ),
      duaWindows: duaWindows ?? this.duaWindows,
      duaFullScreenEnabled: duaFullScreenEnabled ?? this.duaFullScreenEnabled,
      myselfReminderEnabled:
          myselfReminderEnabled ?? this.myselfReminderEnabled,
      myselfTimes: myselfTimes == null
          ? this.myselfTimes
          : uniqueDuaTimes(myselfTimes),
      myselfFullScreenEnabled:
          myselfFullScreenEnabled ?? this.myselfFullScreenEnabled,
      individualDuaReminderEnabled:
          individualDuaReminderEnabled ?? this.individualDuaReminderEnabled,
      individualDuaTimes: individualDuaTimes == null
          ? this.individualDuaTimes
          : uniqueDuaTimes(individualDuaTimes),
      individualDuaFullScreenEnabled:
          individualDuaFullScreenEnabled ?? this.individualDuaFullScreenEnabled,
      duaCardSeconds: duaCardSeconds ?? this.duaCardSeconds,
      duaDisplayMode: duaDisplayMode ?? this.duaDisplayMode,
      duaVibrationEnabled: duaVibrationEnabled ?? this.duaVibrationEnabled,
      duaAmeenEnabled: duaAmeenEnabled ?? this.duaAmeenEnabled,
      prayerAlerts: prayerAlerts ?? this.prayerAlerts,
      alertsMigrated: alertsMigrated ?? this.alertsMigrated,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      hijriAdjustmentDays: hijriAdjustmentDays ?? this.hijriAdjustmentDays,
      periodMode: periodMode ?? this.periodMode,
      quranFont: quranFont ?? this.quranFont,
      quranArabicScale: quranArabicScale ?? this.quranArabicScale,
      quranTranslationScale:
          quranTranslationScale ?? this.quranTranslationScale,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'locationLabel': locationLabel,
      'locationSource': locationSource.name,
      'timezone': timezone,
      'calculationMethod': calculationMethod.name,
      'calculationMethodChosenManually': calculationMethodChosenManually,
      'asrMethod': asrMethod.name,
      'asrMethodChosenManually': asrMethodChosenManually,
      'highLatitudeRule': highLatitudeRule.name,
      'highLatitudeRuleChosenManually': highLatitudeRuleChosenManually,
      'customFajrAngle': customFajrAngle,
      'customIshaAngle': customIshaAngle,
      'manualAdjustments': manualAdjustments.map(
        (prayer, minutes) => MapEntry(prayer.name, minutes),
      ),
      'notificationsEnabled': notificationsEnabled,
      'callScreenEnabled': callScreenEnabled,
      'pauseBeforeDismissing': pauseBeforeDismissing,
      'athanEnabled': athanEnabled,
      'athanSound': athanSound.name,
      'cambridgeDefaultApplied': cambridgeDefaultApplied,
      'duhaReminderEnabled': duhaReminderEnabled,
      'qiyamReminderEnabled': qiyamReminderEnabled,
      'duaReminderEnabled': duaReminderEnabled,
      'duaTimes': duaTimes.map((time) => time.toJson()).toList(),
      'duaLeadMinutes': duaLeadMinutes,
      'duaAnchor': duaAnchor.name,
      'duaBeforeEnabled': duaBeforeEnabled,
      'duaCustomMinuteOfDay': duaCustomMinuteOfDay,
      'duaWindows': duaWindows.map((w) => w.name).toList(),
      'duaFullScreenEnabled': duaFullScreenEnabled,
      'myselfReminderEnabled': myselfReminderEnabled,
      'myselfTimes': myselfTimes.map((time) => time.toJson()).toList(),
      'myselfFullScreenEnabled': myselfFullScreenEnabled,
      'individualDuaReminderEnabled': individualDuaReminderEnabled,
      'individualDuaTimes': individualDuaTimes
          .map((time) => time.toJson())
          .toList(),
      'individualDuaFullScreenEnabled': individualDuaFullScreenEnabled,
      'duaCardSeconds': duaCardSeconds,
      'duaDisplayMode': duaDisplayMode.name,
      'duaVibrationEnabled': duaVibrationEnabled,
      'duaAmeenEnabled': duaAmeenEnabled,
      // The per-prayer alert chosen from each row's symbol. Without these
      // two keys a choice lasted only until the app was closed, and the
      // background isolate and App Guard read an empty map.
      'prayerAlerts': prayerAlerts.map(
        (key, mode) => MapEntry(key, mode.name),
      ),
      'alertsMigrated': alertsMigrated,
      'snoozeMinutes': snoozeMinutes,
      'hijriAdjustmentDays': hijriAdjustmentDays,
      'periodMode': periodMode,
      'quranFont': quranFont.name,
      'quranArabicScale': quranArabicScale,
      'quranTranslationScale': quranTranslationScale,
    };
  }

  factory PrayerSettings.fromJson(Map<String, dynamic> json) {
    final rawAdjustments =
        (json['manualAdjustments'] as Map?)?.cast<String, dynamic>() ?? {};
    final adjustments = <SalahPrayer, int>{};
    for (final entry in rawAdjustments.entries) {
      final prayer = SalahPrayer.fromName(entry.key);
      if (prayer != null) {
        adjustments[prayer] = (entry.value as num).toInt();
      }
    }

    T enumByName<T extends Enum>(List<T> values, Object? name, T fallback) {
      if (name is! String) return fallback;
      for (final v in values) {
        if (v.name == name) return v;
      }
      return fallback;
    }

    final calculationMethod = enumByName(
      CalculationMethodOption.values,
      json['calculationMethod'],
      CalculationMethodOption.isna,
    );
    // Older saves have no flag. A method other than the old default was
    // picked by hand, so a new location must not replace it.
    final chosenManually =
        json['calculationMethodChosenManually'] as bool? ??
        calculationMethod != CalculationMethodOption.isna;

    return PrayerSettings(
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      locationLabel: json['locationLabel'] as String?,
      locationSource: enumByName(
        LocationSource.values,
        json['locationSource'],
        LocationSource.device,
      ),
      timezone: json['timezone'] as String?,
      calculationMethod: calculationMethod,
      calculationMethodChosenManually: chosenManually,
      asrMethod: enumByName(
        AsrMethod.values,
        json['asrMethod'],
        AsrMethod.standard,
      ),
      asrMethodChosenManually:
          json['asrMethodChosenManually'] as bool? ?? false,
      highLatitudeRule: enumByName(
        HighLatitudeRuleOption.values,
        json['highLatitudeRule'],
        HighLatitudeRuleOption.middleOfTheNight,
      ),
      highLatitudeRuleChosenManually:
          json['highLatitudeRuleChosenManually'] as bool? ?? false,
      customFajrAngle: (json['customFajrAngle'] as num?)?.toDouble() ?? 18.0,
      customIshaAngle: (json['customIshaAngle'] as num?)?.toDouble() ?? 17.0,
      manualAdjustments: adjustments,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      // Note: a legacy 'reminderStyle' key may exist in stored settings from
      // older builds; it is intentionally ignored.
      callScreenEnabled: json['callScreenEnabled'] as bool? ?? true,
      pauseBeforeDismissing: json['pauseBeforeDismissing'] as bool? ?? false,
      athanEnabled: json['athanEnabled'] as bool? ?? true,
      athanSound: AthanSound.fromName(json['athanSound'] as String?),
      cambridgeDefaultApplied:
          json['cambridgeDefaultApplied'] as bool? ?? false,
      duhaReminderEnabled: json['duhaReminderEnabled'] as bool? ?? false,
      qiyamReminderEnabled: json['qiyamReminderEnabled'] as bool? ?? false,
      duaReminderEnabled: json['duaReminderEnabled'] as bool? ?? false,
      duaTimes: () {
        final raw = json['duaTimes'];
        if (raw is List) {
          return uniqueDuaTimes([
            for (final entry in raw)
              if (DuaTime.fromJson(entry) != null) DuaTime.fromJson(entry)!,
          ]);
        }
        final anchor = json['duaAnchor'] is String
            ? DuaAnchor.fromName(json['duaAnchor'] as String)
            : DuaAnchor.fromLegacyWindow(() {
                final parsed = <DuaWindow>[
                  for (final n in (json['duaWindows'] as List?) ?? const [])
                    if (DuaWindow.fromName(n as String?) != null)
                      DuaWindow.fromName(n)!,
                ];
                return parsed.isEmpty ? DuaWindow.beforeMaghrib : parsed.first;
              }());
        final custom = (json['duaCustomMinuteOfDay'] as num?)?.toInt();
        final before = json['duaBeforeEnabled'] as bool? ?? true;
        return [
          if (before)
            DuaTime.before(
              minutes: snapDuaLeadMinutes(
                (json['duaLeadMinutes'] as num?)?.toInt() ?? 40,
              ),
              anchor: anchor,
            ),
          if (custom != null && custom >= 0 && custom <= 1439)
            DuaTime.clock(custom),
        ];
      }(),
      duaWindows: () {
        final parsed = <DuaWindow>[
          for (final n in (json['duaWindows'] as List?) ?? const [])
            if (DuaWindow.fromName(n as String?) != null)
              DuaWindow.fromName(n)!,
        ];
        return parsed.isEmpty ? const [DuaWindow.beforeMaghrib] : parsed;
      }(),
      duaFullScreenEnabled: json['duaFullScreenEnabled'] as bool? ?? false,
      myselfReminderEnabled: json['myselfReminderEnabled'] as bool? ?? false,
      myselfTimes: () {
        final raw = json['myselfTimes'];
        if (raw is! List) return const [DuaTime.before()];
        return uniqueDuaTimes([
          for (final entry in raw)
            if (DuaTime.fromJson(entry) != null) DuaTime.fromJson(entry)!,
        ]);
      }(),
      myselfFullScreenEnabled:
          json['myselfFullScreenEnabled'] as bool? ?? false,
      individualDuaReminderEnabled:
          json['individualDuaReminderEnabled'] as bool? ?? false,
      individualDuaTimes: () {
        final raw = json['individualDuaTimes'];
        if (raw is! List) return const [DuaTime.before()];
        return uniqueDuaTimes([
          for (final entry in raw)
            if (DuaTime.fromJson(entry) != null) DuaTime.fromJson(entry)!,
        ]);
      }(),
      individualDuaFullScreenEnabled:
          json['individualDuaFullScreenEnabled'] as bool? ?? false,
      duaCardSeconds: (json['duaCardSeconds'] as num?)?.toInt() == 60 ? 60 : 30,
      duaDisplayMode: DuaDisplayMode.fromName(
        json['duaDisplayMode'] as String?,
      ),
      duaVibrationEnabled: json['duaVibrationEnabled'] as bool? ?? true,
      duaAmeenEnabled: json['duaAmeenEnabled'] as bool? ?? true,
      prayerAlerts: () {
        final raw = json['prayerAlerts'];
        if (raw is! Map) return const <String, PrayerAlertMode>{};
        final out = <String, PrayerAlertMode>{};
        for (final entry in raw.entries) {
          final mode = PrayerAlertMode.fromName(entry.value as String?);
          if (mode != null) out[entry.key.toString()] = mode;
        }
        return out;
      }(),
      alertsMigrated: json['alertsMigrated'] as bool? ?? false,
      snoozeMinutes: (json['snoozeMinutes'] as num?)?.toInt() ?? 10,
      hijriAdjustmentDays: ((json['hijriAdjustmentDays'] as num?)?.toInt() ?? 0)
          .clamp(-2, 2),
      periodMode: json['periodMode'] as bool? ?? false,
      quranFont: enumByName(
        QuranFontOption.values,
        json['quranFont'],
        QuranFontOption.scheherazadeNew,
      ),
      quranArabicScale: clampQuranTextScale(
        (json['quranArabicScale'] as num?)?.toDouble() ?? 1,
      ),
      quranTranslationScale: clampQuranTextScale(
        (json['quranTranslationScale'] as num?)?.toDouble() ?? 1,
      ),
    );
  }

  /// The calculation method for [country] until the person picks one
  /// themselves. [countryCode] is the ISO code, which wins over the name
  /// because a phone in another language still returns the same code.
  ///
  /// A country is mapped to its own religious authority when that authority
  /// has a Sunni method in the prayer library. Everyone else uses the
  /// Muslim World League. Sect-specific methods are never suggested.
  ///
  /// Returns null when the place has no country, so the current method is
  /// left alone.
  static CalculationMethodOption? suggestMethodForCountry(
    String? country, {
    String? countryCode,
  }) {
    const byCode = <String, CalculationMethodOption>{
      'US': CalculationMethodOption.isna,
      'CA': CalculationMethodOption.isna,
      'ID': CalculationMethodOption.kemenag,
      'MY': CalculationMethodOption.jakim,
      'BN': CalculationMethodOption.jakim,
      'SG': CalculationMethodOption.muis,
      'TR': CalculationMethodOption.diyanet,
      'CY': CalculationMethodOption.diyanet,
      'EG': CalculationMethodOption.egyptian,
      'SY': CalculationMethodOption.egyptian,
      'LB': CalculationMethodOption.egyptian,
      'IQ': CalculationMethodOption.egyptian,
      'LY': CalculationMethodOption.egyptian,
      'SD': CalculationMethodOption.egyptian,
      'SS': CalculationMethodOption.egyptian,
      'PS': CalculationMethodOption.egyptian,
      'PK': CalculationMethodOption.karachi,
      'IN': CalculationMethodOption.karachi,
      'BD': CalculationMethodOption.karachi,
      'AF': CalculationMethodOption.karachi,
      'NP': CalculationMethodOption.karachi,
      'SA': CalculationMethodOption.ummAlQura,
      'BH': CalculationMethodOption.ummAlQura,
      'YE': CalculationMethodOption.ummAlQura,
      'AE': CalculationMethodOption.dubai,
      'KW': CalculationMethodOption.kuwait,
      'QA': CalculationMethodOption.qatar,
      'JO': CalculationMethodOption.jordan,
      'MA': CalculationMethodOption.morocco,
      'EH': CalculationMethodOption.morocco,
      'TN': CalculationMethodOption.tunisia,
      'DZ': CalculationMethodOption.algeria,
      'RU': CalculationMethodOption.russia,
      'FR': CalculationMethodOption.france,
      'PT': CalculationMethodOption.portugal,
      'GB': CalculationMethodOption.moonsightingCommittee,
      'IE': CalculationMethodOption.moonsightingCommittee,
      'IM': CalculationMethodOption.moonsightingCommittee,
      'JE': CalculationMethodOption.moonsightingCommittee,
      'GG': CalculationMethodOption.moonsightingCommittee,
      'GI': CalculationMethodOption.moonsightingCommittee,
    };
    final code = countryCode?.trim().toUpperCase();
    if (code != null && code.isNotEmpty) {
      return byCode[code] ?? CalculationMethodOption.muslimWorldLeague;
    }
    final name = country?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return null;
    const byName = <String, CalculationMethodOption>{
      'united states': CalculationMethodOption.isna,
      'canada': CalculationMethodOption.isna,
      'indonesia': CalculationMethodOption.kemenag,
      'malaysia': CalculationMethodOption.jakim,
      'brunei': CalculationMethodOption.jakim,
      'singapore': CalculationMethodOption.muis,
      'turkey': CalculationMethodOption.diyanet,
      'türkiye': CalculationMethodOption.diyanet,
      'cyprus': CalculationMethodOption.diyanet,
      'egypt': CalculationMethodOption.egyptian,
      'syria': CalculationMethodOption.egyptian,
      'lebanon': CalculationMethodOption.egyptian,
      'iraq': CalculationMethodOption.egyptian,
      'libya': CalculationMethodOption.egyptian,
      'sudan': CalculationMethodOption.egyptian,
      'south sudan': CalculationMethodOption.egyptian,
      'palestinian territory': CalculationMethodOption.egyptian,
      'pakistan': CalculationMethodOption.karachi,
      'india': CalculationMethodOption.karachi,
      'bangladesh': CalculationMethodOption.karachi,
      'afghanistan': CalculationMethodOption.karachi,
      'nepal': CalculationMethodOption.karachi,
      'saudi arabia': CalculationMethodOption.ummAlQura,
      'bahrain': CalculationMethodOption.ummAlQura,
      'yemen': CalculationMethodOption.ummAlQura,
      'united arab emirates': CalculationMethodOption.dubai,
      'kuwait': CalculationMethodOption.kuwait,
      'qatar': CalculationMethodOption.qatar,
      'jordan': CalculationMethodOption.jordan,
      'morocco': CalculationMethodOption.morocco,
      'western sahara': CalculationMethodOption.morocco,
      'tunisia': CalculationMethodOption.tunisia,
      'algeria': CalculationMethodOption.algeria,
      'russia': CalculationMethodOption.russia,
      'france': CalculationMethodOption.france,
      'portugal': CalculationMethodOption.portugal,
      'united kingdom': CalculationMethodOption.moonsightingCommittee,
      'ireland': CalculationMethodOption.moonsightingCommittee,
      'isle of man': CalculationMethodOption.moonsightingCommittee,
      'jersey': CalculationMethodOption.moonsightingCommittee,
      'guernsey': CalculationMethodOption.moonsightingCommittee,
      'gibraltar': CalculationMethodOption.moonsightingCommittee,
    };
    return byName[name] ?? CalculationMethodOption.muslimWorldLeague;
  }

  /// Asr shadow length for [country]. Hanafi timetables use twice the
  /// object's shadow. Shafi'i, Maliki, and Hanbali timetables use one
  /// shadow length, which is [AsrMethod.standard].
  ///
  /// Returns null when the place has no country.
  static AsrMethod? suggestAsrMethodForCountry(
    String? country, {
    String? countryCode,
  }) {
    const hanafiCodes = {
      'AF',
      'AL',
      'AZ',
      'BD',
      'BA',
      'BG',
      'CN',
      'CY',
      'IN',
      'KZ',
      'XK',
      'KG',
      'ME',
      'MK',
      'NP',
      'PK',
      'RU',
      'RS',
      'TJ',
      'TR',
      'TM',
      'UZ',
    };
    final code = countryCode?.trim().toUpperCase();
    if (code != null && code.isNotEmpty) {
      return hanafiCodes.contains(code) ? AsrMethod.hanafi : AsrMethod.standard;
    }
    final name = country?.trim().toLowerCase() ?? '';
    if (name.isEmpty) return null;
    const hanafiNames = {
      'afghanistan',
      'albania',
      'azerbaijan',
      'bangladesh',
      'bosnia and herzegovina',
      'bulgaria',
      'china',
      'cyprus',
      'india',
      'kazakhstan',
      'kosovo',
      'kyrgyzstan',
      'montenegro',
      'north macedonia',
      'nepal',
      'pakistan',
      'russia',
      'serbia',
      'tajikistan',
      'turkey',
      'türkiye',
      'turkmenistan',
      'uzbekistan',
    };
    return hanafiNames.contains(name) ? AsrMethod.hanafi : AsrMethod.standard;
  }

  /// High-latitude fallback for [latitude].
  ///
  /// Above 48 degrees north or south, Fajr and Isha angles are often never
  /// reached. The prayer library recommends one seventh of the night there.
  /// Closer to the equator, the middle of the night is the right fallback
  /// and it rarely has to step in.
  static HighLatitudeRuleOption suggestHighLatitudeRule(double latitude) {
    if (latitude.abs() > 48) {
      return HighLatitudeRuleOption.seventhOfTheNight;
    }
    return HighLatitudeRuleOption.middleOfTheNight;
  }
}
