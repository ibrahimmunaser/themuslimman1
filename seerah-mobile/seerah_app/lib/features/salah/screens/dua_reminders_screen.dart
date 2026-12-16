import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/premium/premium_gate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../l10n/salah_phrases.dart';
import '../../home_widgets/home_widget_service.dart'
    show HomeWidgetService, kHideLovedNamesOnWidgetKey;
import '../models/dua.dart';
import '../state/app_controller.dart';
import '../utils/formatting.dart';
import 'dua_card_screen.dart';

/// "Du'a for loved ones": make dua now, the people, and the next reminder.
/// Vibration, schedules, full screen, and duration live in settings. Each
/// person carries their own choice of suggested du'a or their own words.
void _openDuaCard(BuildContext context, AppController controller) {
  final settings = controller.settings;
  Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => DuaCardScreen(
        people: controller.duaPeople,
        seconds: settings.duaCardSeconds,
        vibrationEnabled: settings.duaVibrationEnabled,
      ),
    ),
  );
}

class DuaRemindersScreen extends StatelessWidget {
  const DuaRemindersScreen({super.key});

  void _openCard(BuildContext context, AppController controller) {
    _openDuaCard(context, controller);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final people = controller.duaPeople;

    return Scaffold(
      appBar: AppBar(title: const Text('Du\'a for loved ones')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: [
                const _HadithCard(),
                const SizedBox(height: 16),
                const _SectionHeader('Your loved ones'),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < people.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        ListTile(
                          leading: Icon(
                            Icons.person_outline,
                            color: AppColors.gold,
                          ),
                          title: Text(_personTitle(people[i])),
                          subtitle: Text(_personSubtitle(people[i])),
                          onTap: () =>
                              _editPerson(context, controller, people, i),
                          trailing: IconButton(
                            tooltip: translateSalah(salahLang, 'Remove'),
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => controller.setDuaPeople([
                              for (var j = 0; j < people.length; j++)
                                if (j != i) people[j],
                            ]),
                          ),
                        ),
                      ],
                      if (people.isNotEmpty) const Divider(height: 1),
                      ListTile(
                        leading: Icon(
                          Icons.add_circle_outline,
                          color: AppColors.gold,
                        ),
                        title: const Text('Add someone'),
                        onTap: () =>
                            _editPerson(context, controller, people, null),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(
                    'Your list stays on this phone.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textReadable,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const _DuaSettingsBody(),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: AppColors.onGold,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: Icon(Icons.favorite, color: AppColors.onGold),
                label: Text(
                  'Make dua now',
                  style: TextStyle(
                    color: AppColors.onGold,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                onPressed: () => _openCard(context, controller),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editPerson(
    BuildContext context,
    AppController controller,
    List<DuaPerson> people,
    int? index,
  ) async {
    // One person is free. More loved ones are Premium.
    if (index == null &&
        people.isNotEmpty &&
        !await ensurePremium(context, PremiumFeature.lovedOnes)) {
      return;
    }
    if (!context.mounted) return;
    final result = await showDialog<DuaPerson>(
      context: context,
      builder: (_) =>
          _PersonDialog(existing: index == null ? null : people[index]),
    );
    if (result == null) return;
    final next = [...people];
    if (index == null) {
      next.add(result);
    } else {
      next[index] = result;
    }
    await controller.setDuaPeople(next);
  }
}

bool _hasPersonalName(DuaPerson person) {
  if (person.relation.isParent) return false;
  final name = person.name.trim();
  return name.isNotEmpty && name != person.relation.label;
}

String _personTitle(DuaPerson person) {
  if (_hasPersonalName(person)) return person.name.trim();
  return translateSalah(salahLang, person.relation.label);
}

String _personSubtitle(DuaPerson person) {
  final status = translateSalah(
    salahLang,
    person.deceased ? 'Passed away' : 'Living',
  );
  final words = translateSalah(salahLang, person.displayMode.label);
  if (!_hasPersonalName(person)) return '$status • $words';
  return '${translateSalah(salahLang, person.relation.label)} • $status • $words';
}

String _duaTimeLabel(DuaTime time) {
  if (time.isClock) {
    final clock = DateTime(
      2020,
      1,
      1,
      time.minuteOfDay ~/ 60,
      time.minuteOfDay % 60,
    );
    return '${translateSalah(salahLang, formatTime(clock))} · ${translateSalah(salahLang, 'Daily')}';
  }
  if (time.anchor == DuaAnchor.lastThird) {
    return translateSalah(salahLang, time.anchor.label);
  }
  return translateSalah(
    salahLang,
    '${time.leadMinutes} min before ${time.anchor.label}',
  );
}

/// The time dialog's hour field does not take focus on its own, so the
/// number pad would stay closed until a second tap. Focus that field once
/// the dialog has laid out.
class _OpenHourKeypad extends StatefulWidget {
  const _OpenHourKeypad({required this.child});
  final Widget child;

  @override
  State<_OpenHourKeypad> createState() => _OpenHourKeypadState();
}

class _OpenHourKeypadState extends State<_OpenHourKeypad> {
  var _retried = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusHour());
  }

  void _focusHour() {
    if (!mounted) return;
    var found = false;
    void visit(Element element) {
      if (found) return;
      if (element.widget is EditableText) {
        found = true;
        (element.widget as EditableText).focusNode.requestFocus();
        return;
      }
      element.visitChildren(visit);
    }

    context.visitChildElements(visit);
    if (!found && !_retried) {
      _retried = true;
      Future<void>.delayed(const Duration(milliseconds: 250), _focusHour);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Keeps loved ones' names off the home-screen widget.
class _WidgetNamesSwitch extends StatefulWidget {
  const _WidgetNamesSwitch();

  @override
  State<_WidgetNamesSwitch> createState() => _WidgetNamesSwitchState();
}

class _WidgetNamesSwitchState extends State<_WidgetNamesSwitch> {
  bool _hide = false;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((prefs) {
      final hide = prefs.getBool(kHideLovedNamesOnWidgetKey) ?? false;
      if (mounted && hide != _hide) setState(() => _hide = hide);
    });
  }

  Future<void> _set(bool value) async {
    setState(() => _hide = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kHideLovedNamesOnWidgetKey, value);
    HomeWidgetService.requestSync(delay: const Duration(milliseconds: 300));
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: const Text('Hide names on the home screen widget'),
      subtitle: Text(
        'The widget says "Someone you love" instead of a name.',
        style: _hint,
      ),
      value: _hide,
      onChanged: _set,
    );
  }
}

class _DuaSettingsBody extends StatelessWidget {
  const _DuaSettingsBody();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final settings = controller.settings;
    final notificationsOn = settings.notificationsEnabled;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader('Reminders'),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                title: const Text('Open full screen'),
                subtitle: Text(
                  'Opens full screen on its own, like the prayer call screen.',
                  style: _hint,
                ),
                value: settings.duaFullScreenEnabled,
                onChanged: (v) async {
                  if (v &&
                      !await ensurePremium(
                        context,
                        PremiumFeature.lovedReminders,
                      )) {
                    return;
                  }
                  // Same permission as the prayer call screen. Without it
                  // Android only shows a banner, so ask for it right here.
                  if (v && !kIsWeb && Platform.isAndroid) {
                    if (!controller.fullScreenIntentPermitted) {
                      await controller.requestFullScreenIntentPermission();
                    } else if (!controller.callScreenOverlayPermitted) {
                      await controller.acceptOverlayGuidance();
                    }
                  }
                  await controller.updateSettings(
                    settings.copyWith(duaFullScreenEnabled: v),
                  );
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Enable reminders'),
                subtitle: Text(
                  !notificationsOn
                      ? 'Turn on prayer reminders in Settings first.'
                      : !settings.hasLocation
                      ? 'Set your location first — the reminders follow the prayer times.'
                      : 'A gentle notification. Tap it to open a quiet moment to make du\'a.',
                  style: _hint,
                ),
                // Shown on only when the phone really lets this app notify.
                value:
                    notificationsOn &&
                    controller.notificationsPermitted &&
                    settings.duaReminderEnabled,
                onChanged: notificationsOn
                    ? (v) async {
                        if (v &&
                            !await ensurePremium(
                              context,
                              PremiumFeature.lovedReminders,
                            )) {
                          return;
                        }
                        if (v && !controller.notificationsPermitted) {
                          await controller.requestNotificationPermission();
                          if (!controller.notificationsPermitted) return;
                        }
                        await controller.updateSettings(
                          settings.copyWith(duaReminderEnabled: v),
                        );
                      }
                    : null,
              ),
              for (var i = 0; i < settings.duaTimes.length; i++) ...[
                const Divider(height: 1),
                ListTile(
                  dense: true,
                  title: Text(_duaTimeLabel(settings.duaTimes[i])),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: translateSalah(salahLang, 'Remove'),
                    onPressed: () => _removeTime(controller, i),
                  ),
                  onTap: () => _editTime(context, controller, i),
                ),
              ],
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.add_circle_outline, color: AppColors.gold),
                title: const Text('Add reminder'),
                onTap: () async {
                  if (!await ensurePremium(
                    context,
                    PremiumFeature.lovedReminders,
                  )) {
                    return;
                  }
                  if (!context.mounted) return;
                  await _addTime(context, controller);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const _SectionHeader('Dua experience'),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text('Dua duration'),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    style: _goldSegmentStyle,
                    segments: const [
                      ButtonSegment(value: 30, label: Text('30 seconds')),
                      ButtonSegment(value: 60, label: Text('1 minute')),
                    ],
                    selected: {settings.duaCardSeconds},
                    onSelectionChanged: (s) => controller.updateSettings(
                      settings.copyWith(duaCardSeconds: s.first),
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Vibration'),
                subtitle: Text(
                  'A gentle pulse when your dua opens.',
                  style: _hint,
                ),
                value: settings.duaVibrationEnabled,
                onChanged: (v) async {
                  if (v &&
                      !await ensurePremium(
                        context,
                        PremiumFeature.lovedReminders,
                      )) {
                    return;
                  }
                  await controller.updateSettings(
                    settings.copyWith(duaVibrationEnabled: v),
                  );
                },
              ),
              const Divider(height: 1),
              ListTile(
                title: const Text('The heart'),
                subtitle: Text(
                  'Tap it to fill the heart and move on. Hold it to go faster.',
                  style: _hint,
                ),
              ),
              if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) ...[
                const Divider(height: 1),
                const _WidgetNamesSwitch(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// Hour and minute fields first, with the number pad already open.
  /// The dialog's own button still opens the clock dial.
  ///
  /// Indonesian (and the other 24-hour app languages) keep hours 00–23 even
  /// when the phone itself is set to a 12-hour clock. Otherwise the fields
  /// look like 21.01 and then reject 20 as invalid.
  Future<TimeOfDay?> _pickClock(BuildContext context, TimeOfDay initial) {
    final localeFormat = MaterialLocalizations.of(
      context,
    ).timeOfDayFormat(alwaysUse24HourFormat: false);
    final localeUses24 = hourFormat(of: localeFormat) != HourFormat.h;
    final use24 = localeUses24 || MediaQuery.alwaysUse24HourFormatOf(context);
    return showTimePicker(
      context: context,
      initialTime: initial,
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: use24),
        child: _OpenHourKeypad(child: child!),
      ),
    );
  }

  Future<void> _addTime(BuildContext context, AppController controller) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Before a prayer'),
              onTap: () => Navigator.pop(sheet, 'before'),
            ),
            ListTile(
              title: const Text('At a set time'),
              onTap: () => Navigator.pop(sheet, 'clock'),
            ),
          ],
        ),
      ),
    );
    if (kind == null || !context.mounted) return;
    final times = [...controller.settings.duaTimes];
    if (kind == 'clock') {
      final picked = await _pickClock(
        context,
        const TimeOfDay(hour: 21, minute: 0),
      );
      if (picked == null) return;
      times.add(DuaTime.clock(picked.hour * 60 + picked.minute));
    } else {
      final next = nextFreeBeforeTime(times) ?? const DuaTime.before();
      times.add(next);
    }
    await controller.updateSettings(
      controller.settings.copyWith(duaTimes: uniqueDuaTimes(times)),
    );
  }

  Future<void> _removeTime(AppController controller, int index) async {
    final times = [...controller.settings.duaTimes]..removeAt(index);
    await controller.updateSettings(
      controller.settings.copyWith(duaTimes: uniqueDuaTimes(times)),
    );
  }

  Future<void> _editTime(
    BuildContext context,
    AppController controller,
    int index,
  ) async {
    final current = controller.settings.duaTimes[index];
    if (current.isClock) {
      final picked = await _pickClock(
        context,
        TimeOfDay(
          hour: current.minuteOfDay ~/ 60,
          minute: current.minuteOfDay % 60,
        ),
      );
      if (picked == null) return;
      final times = [...controller.settings.duaTimes];
      times[index] = DuaTime.clock(picked.hour * 60 + picked.minute);
      await controller.updateSettings(
        controller.settings.copyWith(duaTimes: uniqueDuaTimes(times)),
      );
      return;
    }
    var minutes = current.leadMinutes;
    var anchor = current.anchor;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialog) => StatefulBuilder(
        builder: (context, setLocal) => AlertDialog(
          title: const Text('Before a prayer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<int>(
                isExpanded: true,
                value: minutes,
                items: [
                  for (final n in kDuaLeadMinutes)
                    DropdownMenuItem(value: n, child: Text('$n min')),
                ],
                onChanged: anchor == DuaAnchor.lastThird
                    ? null
                    : (v) => setLocal(() => minutes = v ?? minutes),
              ),
              DropdownButton<DuaAnchor>(
                isExpanded: true,
                value: anchor,
                items: [
                  for (final a in DuaAnchor.values)
                    DropdownMenuItem(value: a, child: Text(a.label)),
                ],
                onChanged: (v) => setLocal(() => anchor = v ?? anchor),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Remove'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    final times = [...controller.settings.duaTimes];
    if (saved == null) return;
    if (saved) {
      times[index] = DuaTime.before(minutes: minutes, anchor: anchor);
    } else {
      times.removeAt(index);
    }
    await controller.updateSettings(
      controller.settings.copyWith(duaTimes: uniqueDuaTimes(times)),
    );
  }
}

TextStyle get _hint => TextStyle(fontSize: 12, color: AppColors.textReadable);

final _goldSegmentStyle = ButtonStyle(
  foregroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) return AppColors.onGold;
    return AppColors.textSecondary;
  }),
  backgroundColor: WidgetStateProperty.resolveWith((states) {
    if (states.contains(WidgetState.selected)) return AppColors.gold;
    return Colors.transparent;
  }),
);

class _HadithEntry {
  const _HadithEntry({
    required this.title,
    required this.text,
    required this.source,
  });
  final String title;
  final String text;
  final String source;
}

// Shortened summaries, not verbatim quotations of the Prophet's ﷺ words
// (the two hadith entries) or line-for-line Qur'an translations (the two
// du'a entries) — each names its exact reference so it can be checked.
const _hadithEntries = [
  _HadithEntry(
    title: 'An angel makes dua for you',
    text:
        'When you make dua for a fellow Muslim in their absence, an angel '
        'says, "Ameen, and may you receive the same."',
    source: 'Sahih Muslim 2733',
  ),
  _HadithEntry(
    title: 'A righteous child\'s dua',
    text:
        'When a person dies, their deeds end except for three: ongoing '
        'charity, beneficial knowledge, and a righteous child who prays '
        'for them.',
    source: 'Sahih Muslim 1631',
  ),
  _HadithEntry(
    title: 'A dua for your parents and believers',
    text:
        'Our Lord, forgive me, my parents, and the believers on the Day '
        'of Reckoning.',
    source: 'Qur\'an 14:41',
  ),
  _HadithEntry(
    title: 'A dua for those who came before us',
    text:
        'Our Lord, forgive us and our fellow believers who preceded us '
        'in faith.',
    source: 'Qur\'an 59:10',
  ),
];

/// Compact, swipeable card: one hadith at a time, with small page-indicator
/// dots below. Doesn't rotate on its own — only a swipe changes the page.
class _HadithCard extends StatefulWidget {
  const _HadithCard();

  @override
  State<_HadithCard> createState() => _HadithCardState();
}

class _HadithCardState extends State<_HadithCard> {
  final _pageController = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A hidden copy of every hadith reserves the height of the
          // tallest one (correct at any text size or language), while the
          // PageView on top is the only thing that actually paints and
          // handles the swipe.
          Stack(
            children: [
              for (final e in _hadithEntries)
                Visibility(
                  visible: false,
                  maintainState: true,
                  maintainAnimation: true,
                  maintainSize: true,
                  child: _HadithContent(e),
                ),
              Positioned.fill(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _hadithEntries.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) =>
                      _HadithContent(_hadithEntries[i]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _hadithEntries.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 7 : 6,
                  height: i == _page ? 7 : 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == _page
                        ? AppColors.gold
                        : AppColors.gold.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HadithContent extends StatelessWidget {
  const _HadithContent(this.entry);
  final _HadithEntry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          entry.title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.gold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.text,
          // Sub-pixel rounding at the wrap boundary can otherwise clip the
          // last letter of a line (e.g. "and" reading as "an"); visible
          // lets that sliver paint instead of being cut off.
          overflow: TextOverflow.visible,
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.source,
          style: TextStyle(fontSize: 11.5, color: AppColors.textReadable),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: AppColors.gold,
        ),
      ),
    );
  }
}

/// Add / edit one person.
class _PersonDialog extends StatefulWidget {
  const _PersonDialog({this.existing});
  final DuaPerson? existing;

  @override
  State<_PersonDialog> createState() => _PersonDialogState();
}

class _PersonDialogState extends State<_PersonDialog> {
  late final TextEditingController _name;
  late DuaRelation _relation;
  late bool _isFemale;
  late bool _deceased;
  late DuaDisplayMode _displayMode;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final stored = e?.name.trim() ?? '';
    _name = TextEditingController(
      text: e != null && stored == e.relation.label ? '' : stored,
    );
    _relation = e?.relation ?? DuaRelation.mother;
    _isFemale = e?.isFemale ?? (_relation.isFemale ?? false);
    _deceased = e?.deceased ?? false;
    _displayMode = e?.displayMode ?? DuaDisplayMode.suggested;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final typed = _relation.isParent ? '' : _name.text.trim();
    Navigator.of(context).pop(
      DuaPerson(
        id:
            widget.existing?.id ??
            DateTime.now().microsecondsSinceEpoch.toString(),
        name: typed.isEmpty ? _relation.label : typed,
        relation: _relation,
        isFemale: _isFemale,
        deceased: _deceased,
        displayMode: _displayMode,
      ),
    );
  }

  /// The suggested wording asks forgiveness when the person has passed
  /// away, and for a named living relation. "Someone else" who is living
  /// is offered guidance and well-being instead.
  bool get _suggestedAsksForgiveness =>
      _displayMode == DuaDisplayMode.suggested &&
      (_deceased || _relation != DuaRelation.other);

  Widget _formNote(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        translateSalah(salahLang, text),
        style: TextStyle(
          fontSize: 12,
          height: 1.35,
          color: AppColors.textReadable,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.existing == null ? 'Add someone' : 'Edit',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Flexible(
              fit: FlexFit.loose,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_relation.isParent) ...[
                      TextField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          isDense: true,
                          labelText: translateSalah(salahLang, 'Name'),
                          hintText: translateSalah(salahLang, _relation.label),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      'Relationship',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 8,
                      children: [
                        for (final r in DuaRelation.values)
                          ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            labelPadding: const EdgeInsets.symmetric(
                              horizontal: 4,
                            ),
                            // The theme's chipTheme.labelStyle is a flat color
                            // applied to both selected and unselected chips alike
                            // (Flutter's ChipThemeData has no per-state text
                            // style), which reads fine unselected but leaves
                            // low-contrast text on a selected (solid accent-
                            // colored) chip in every one of the 8 color themes.
                            // Overriding per-chip here, same pattern as the
                            // reference screen's FilterChips, fixes that for all
                            // of them: a color guaranteed to contrast with
                            // [AppColors.gold] when selected.
                            label: Text(
                              r.label,
                              style: TextStyle(
                                fontSize: 13,
                                color: _relation == r
                                    ? AppColors.onGold
                                    : AppColors.textSecondary,
                              ),
                            ),
                            selected: _relation == r,
                            selectedColor: AppColors.gold,
                            onSelected: (_) => setState(() {
                              _relation = r;
                              final implied = r.isFemale;
                              if (implied != null) _isFemale = implied;
                            }),
                          ),
                      ],
                    ),
                    if (_relation.isFemale == null) ...[
                      const SizedBox(height: 12),
                      SegmentedButton<bool>(
                        expandedInsets: EdgeInsets.zero,
                        showSelectedIcon: false,
                        style: _goldSegmentStyle,
                        segments: const [
                          ButtonSegment(value: false, label: Text('Male')),
                          ButtonSegment(value: true, label: Text('Female')),
                        ],
                        selected: {_isFemale},
                        onSelectionChanged: (s) =>
                            setState(() => _isFemale = s.first),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      expandedInsets: EdgeInsets.zero,
                      showSelectedIcon: false,
                      style: _goldSegmentStyle,
                      segments: const [
                        ButtonSegment(value: false, label: Text('Living')),
                        ButtonSegment(value: true, label: Text('Passed away')),
                      ],
                      selected: {_deceased},
                      onSelectionChanged: (s) =>
                          setState(() => _deceased = s.first),
                    ),
                    if (!_deceased)
                      _formNote(
                        'You can ask Allah to guide a living non-Muslim loved one.',
                      ),
                    const SizedBox(height: 12),
                    Text(
                      'Du\'a',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    SegmentedButton<DuaDisplayMode>(
                      expandedInsets: EdgeInsets.zero,
                      showSelectedIcon: false,
                      style: _goldSegmentStyle,
                      segments: [
                        for (final mode in DuaDisplayMode.values)
                          ButtonSegment(
                            value: mode,
                            label: Text(
                              mode == DuaDisplayMode.suggested
                                  ? 'Suggested'
                                  : 'Own words',
                            ),
                          ),
                      ],
                      selected: {_displayMode},
                      onSelectionChanged: (s) =>
                          setState(() => _displayMode = s.first),
                    ),
                    if (_suggestedAsksForgiveness)
                      _formNote(
                        'Du\'as of forgiveness are for Muslim loved ones.',
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(onPressed: _save, child: const Text('Save')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
