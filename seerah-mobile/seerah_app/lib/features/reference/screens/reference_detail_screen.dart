import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/part_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/system_insets.dart';
import '../../../core/widgets/profile_avatar_button.dart';
import '../../../core/widgets/ui_kit.dart';
import '../../../l10n/app_strings.dart';
import '../../../l10n/course_packs.dart';
import '../data/reference_data.dart';

class ReferenceDetailScreen extends ConsumerWidget {
  final String sectionId;
  const ReferenceDetailScreen({super.key, required this.sectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(courseLangProvider);
    final section = kReferenceSections.firstWhere(
      (s) => s.id == sectionId,
      orElse: () => const ReferenceSection(
        id: '',
        title: 'Not Found',
        titleAr: 'غير موجود',
        description: '',
        descriptionAr: '',
      ),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(section.localizedTitle(lang)),
        actions: const [ProfileAvatarButton()],
      ),
      body: AppGradientBackground(
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: bottomSystemInset(context)),
            child: _buildContent(context, lang),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, String lang) {
    switch (sectionId) {
      case 'family-household':
        return _FamilyHouseholdContent(lang: lang);
      case 'timeline':
        return _TimelineContent(lang: lang);
      case 'key-people':
        return _KeyPeopleContent(lang: lang);
      case 'battles':
        return _BattlesContent(lang: lang);
      case 'miracles':
        return _MiraclesContent(lang: lang);
      case 'important-terms':
        return _TermsContent(lang: lang);
      case 'places-maps':
        return _PlacesContent(lang: lang);
      case 'tribes-lineage':
        return _TribesContent(lang: lang);
      default:
        return Center(
          child: Text(
            t(lang, 'sectionNotYetAvailable'),
            style: TextStyle(color: AppColors.textSecondary),
          ),
        );
    }
  }
}

// ── Shared widgets ────────────────────────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const _SectionHeader({required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubTitle extends StatelessWidget {
  final String text;
  const _SubTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ── Family & Household ────────────────────────────────────────────────────────

class _FamilyHouseholdContent extends StatelessWidget {
  final String lang;
  const _FamilyHouseholdContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _SectionHeader(
          title: t(lang, 'familyHousehold'),
          subtitle: t(lang, 'wivesChildrenHousehold'),
        ).animate().fadeIn(duration: 400.ms),

        _SubTitle(t(lang, 'wivesOfProphet')),
        ...kWives.asMap().entries.map((e) {
          final w = e.value;
          return _InfoCard(
            title: w.localizedName(lang),
            subtitle: w.hasChildren ? t(lang, 'hadChildrenWithProphet') : null,
            body: w.localizedNotes(lang),
            accentColor: w.hasChildren
                ? AppColors.textOn(AppColors.success)
                : AppColors.textReadable,
          ).animate(delay: (e.key * 40).ms).fadeIn(duration: 300.ms);
        }),

        _SubTitle(t(lang, 'childrenOfProphet')),
        ...kChildren.asMap().entries.map((e) {
          final c = e.value;
          return _InfoCard(
            title: c.localizedName(lang),
            subtitle: tv(lang, 'motherLabel', {
              'name': c.localizedMother(lang),
            }),
            body: c.localizedNotes(lang),
          ).animate(delay: (e.key * 40).ms).fadeIn(duration: 300.ms);
        }),

        _NoteCard(t(lang, 'historicalNote'), t(lang, 'rayhanaNote')),
      ],
    );
  }
}

// ── Timeline ──────────────────────────────────────────────────────────────────

class _TimelineContent extends StatelessWidget {
  final String lang;
  const _TimelineContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _SectionHeader(
          title: t(lang, 'timelineOfSeerah'),
          subtitle: t(lang, 'datesApproximate'),
        ).animate().fadeIn(duration: 400.ms),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Column(
            children: kTimeline.asMap().entries.map((entry) {
              final i = entry.key;
              final event = entry.value;
              return _TimelineItem(
                event: event,
                isLast: i == kTimeline.length - 1,
                lang: lang,
              ).animate(delay: (i * 40).ms).fadeIn(duration: 300.ms);
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final TimelineEvent event;
  final bool isLast;
  final String lang;
  const _TimelineItem({
    required this.event,
    required this.isLast,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    // The connector line is a positioned Stack layer spanning the full row
    // height, so no IntrinsicHeight pass is needed to size the left column.
    return Stack(
      children: [
        if (!isLast)
          PositionedDirectional(
            // Centered under the 12px dot inside the 32px gutter (flips with
            // the reading direction so it stays under the dot in RTL).
            start: 15.25,
            top: 16,
            bottom: 0,
            child: Container(
              width: 1.5,
              color: AppColors.gold.withValues(alpha: 0.2),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left column: dot
            SizedBox(
              width: 32,
              child: Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.goldDark, width: 2),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            // Right: content
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.date,
                      style: TextStyle(
                        color: AppColors.goldText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.localizedTitle(lang),
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.localizedDescription(lang),
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Key People ────────────────────────────────────────────────────────────────

class _KeyPeopleContent extends StatefulWidget {
  final String lang;
  const _KeyPeopleContent({required this.lang});

  @override
  State<_KeyPeopleContent> createState() => _KeyPeopleContentState();
}

class _KeyPeopleContentState extends State<_KeyPeopleContent> {
  String _search = '';
  String? _filter;

  final _ctrl = TextEditingController();

  List<String?> get _categories {
    final cats = kKeyPeople.map((p) => p.category).toSet().toList()..sort();
    return [null, ...cats];
  }

  List<PersonEntry> get _filtered {
    return kKeyPeople.where((p) {
      final matchSearch =
          _search.isEmpty ||
          p.name.toLowerCase().contains(_search) ||
          p.role.toLowerCase().contains(_search) ||
          p.description.toLowerCase().contains(_search) ||
          p.nameAr.contains(_search) ||
          p.roleAr.contains(_search) ||
          p.descriptionAr.contains(_search) ||
          p.localizedName(widget.lang).toLowerCase().contains(_search) ||
          p.localizedRole(widget.lang).toLowerCase().contains(_search) ||
          p.localizedDescription(widget.lang).toLowerCase().contains(_search);
      final matchFilter = _filter == null || p.category == _filter;
      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final people = _filtered;
    return Column(
      children: [
        // Search
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _ctrl,
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: t(lang, 'searchPeopleEllipsis'),
              hintStyle: TextStyle(color: AppColors.textReadable),
              prefixIcon: Icon(
                Icons.search,
                size: 20,
                color: AppColors.textReadable,
              ),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textReadable,
                      ),
                      tooltip: t(lang, 'clearSearch'),
                      onPressed: () {
                        _ctrl.clear();
                        setState(() => _search = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        // Filter chips
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _categories.map((cat) {
              final label = cat == null
                  ? t(lang, 'all')
                  : (lang == 'ar'
                        ? kKeyPeople
                              .firstWhere((p) => p.category == cat)
                              .categoryAr
                        : CoursePacks.phrase(lang, cat));
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: _filter == cat
                          ? AppColors.onGold
                          : AppColors.textSecondary,
                    ),
                  ),
                  selected: _filter == cat,
                  onSelected: (_) => setState(() => _filter = cat),
                  backgroundColor: AppColors.card,
                  selectedColor: AppColors.gold,
                  side: BorderSide(color: AppColors.gold),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Results
        Expanded(
          child: people.isEmpty
              ? Center(
                  child: Text(
                    t(lang, 'noResultsFound'),
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  itemCount: people.length,
                  itemBuilder: (ctx, i) {
                    final p = people[i];
                    return _InfoCard(
                      title: p.localizedName(lang),
                      subtitle: p.localizedRole(lang),
                      body: p.localizedDescription(lang),
                      tag: p.localizedCategory(lang),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ── Battles ───────────────────────────────────────────────────────────────────

class _BattlesContent extends StatelessWidget {
  final String lang;
  const _BattlesContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _SectionHeader(
          title: t(lang, 'battlesExpeditions'),
          subtitle: t(lang, 'majorMilitaryEvents'),
        ).animate().fadeIn(duration: 400.ms),
        ...kBattles.asMap().entries.map((e) {
          final b = e.value;
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          b.localizedName(lang),
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.goldFaded,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          b.localizedType(lang),
                          style: TextStyle(
                            color: AppColors.goldText,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: AppColors.textReadable,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        b.date,
                        style: TextStyle(
                          color: AppColors.textReadable,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        Icons.flag_outlined,
                        size: 12,
                        color: AppColors.textReadable,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          b.localizedOutcome(lang),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    b.localizedSignificance(lang),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ).animate(delay: (e.key * 50).ms).fadeIn(duration: 300.ms),
          );
        }),
      ],
    );
  }
}

// ── Miracles ──────────────────────────────────────────────────────────────────

class _MiraclesContent extends StatelessWidget {
  final String lang;
  const _MiraclesContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _SectionHeader(
          title: t(lang, 'miraclesAndSigns'),
          subtitle: t(lang, 'verifiedNarrations'),
        ).animate().fadeIn(duration: 400.ms),

        _NoteCard(
          t(lang, 'sourceVerification'),
          t(lang, 'sourceVerificationBody'),
        ),

        ...kMiracles.asMap().entries.map((e) {
          final m = e.value;
          final isQuran = m.source.contains('Qur');
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.gold),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.localizedTitle(lang),
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isQuran
                                ? AppColors.goldFaded
                                : AppColors.success.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isQuran
                                  ? AppColors.gold.withValues(alpha: 0.4)
                                  : AppColors.success.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Text(
                            m.localizedSource(lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.textOn(
                                isQuran ? AppColors.gold : AppColors.success,
                              ),
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    m.localizedDescription(lang),
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ).animate(delay: (e.key * 50).ms).fadeIn(duration: 300.ms),
          );
        }),
      ],
    );
  }
}

// ── Terms ─────────────────────────────────────────────────────────────────────

class _TermsContent extends StatefulWidget {
  final String lang;
  const _TermsContent({required this.lang});

  @override
  State<_TermsContent> createState() => _TermsContentState();
}

class _TermsContentState extends State<_TermsContent> {
  String _search = '';
  String? _filter;
  final _ctrl = TextEditingController();

  List<String?> get _categories {
    final cats = kTerms.map((t) => t.category).toSet().toList()..sort();
    return [null, ...cats];
  }

  List<TermEntry> get _filtered {
    return kTerms.where((term) {
      final matchSearch =
          _search.isEmpty ||
          term.arabic.contains(_search) ||
          term.transliteration.toLowerCase().contains(_search) ||
          term.definition.toLowerCase().contains(_search) ||
          term.definitionAr.contains(_search) ||
          term.localizedDefinition(widget.lang).toLowerCase().contains(_search);
      final matchFilter = _filter == null || term.category == _filter;
      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final terms = _filtered;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _ctrl,
            onChanged: (v) => setState(() => _search = v.toLowerCase()),
            decoration: InputDecoration(
              hintText: t(lang, 'searchTermsEllipsis'),
              hintStyle: TextStyle(color: AppColors.textReadable),
              prefixIcon: Icon(
                Icons.search,
                size: 20,
                color: AppColors.textReadable,
              ),
              suffixIcon: _search.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      tooltip: t(lang, 'clearSearch'),
                      onPressed: () {
                        _ctrl.clear();
                        setState(() => _search = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _categories.map((cat) {
              final label = cat == null
                  ? t(lang, 'all')
                  : (lang == 'ar'
                        ? kTerms
                              .firstWhere((term) => term.category == cat)
                              .categoryAr
                        : CoursePacks.phrase(lang, cat));
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: _filter == cat
                          ? AppColors.onGold
                          : AppColors.textSecondary,
                    ),
                  ),
                  selected: _filter == cat,
                  onSelected: (_) => setState(() => _filter = cat),
                  backgroundColor: AppColors.card,
                  selectedColor: AppColors.gold,
                  side: BorderSide(color: AppColors.gold),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: terms.isEmpty
              ? Center(
                  child: Text(
                    t(lang, 'noResultsFound'),
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                  itemCount: terms.length,
                  itemBuilder: (ctx, i) {
                    final term = terms[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.gold),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 52,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    term.arabic,
                                    textAlign: TextAlign.right,
                                    style: TextStyle(
                                      color: AppColors.goldText,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        term.transliteration,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: AppColors.textPrimary,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.border,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        term.localizedCategory(lang),
                                        style: TextStyle(
                                          color: AppColors.textReadable,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  term.localizedDefinition(lang),
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ── Places ────────────────────────────────────────────────────────────────────

class _PlacesContent extends StatelessWidget {
  final String lang;
  const _PlacesContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    final cats = kPlaces.map((p) => p.category).toSet().toList();
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _SectionHeader(
          title: t(lang, 'placesAndMaps'),
          subtitle: t(lang, 'keyCitiesRoutes'),
        ).animate().fadeIn(duration: 400.ms),

        ...cats.map((cat) {
          final places = kPlaces.where((p) => p.category == cat).toList();
          final catLabel = lang == 'ar'
              ? places.first.categoryAr
              : CoursePacks.phrase(lang, cat);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SubTitle(catLabel),
              ...places.map(
                (p) => _InfoCard(
                  title: p.localizedName(lang),
                  body: p.localizedSignificance(lang),
                ),
              ),
            ],
          );
        }),
      ],
    );
  }
}

// ── Tribes & Lineage ──────────────────────────────────────────────────────────

class _TribesContent extends StatelessWidget {
  final String lang;
  const _TribesContent({required this.lang});

  @override
  Widget build(BuildContext context) {
    final isAr = lang == 'ar';
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        _SectionHeader(
          title: t(lang, 'tribesAndLineage'),
          subtitle: t(lang, 'prophetLineageAndTribes'),
        ).animate().fadeIn(duration: 400.ms),

        _SubTitle(t(lang, 'prophetLineageSummary')),
        _LineageCard(lang: lang).animate(delay: 100.ms).fadeIn(),

        _SubTitle(t(lang, 'qurayshClansMakkah')),
        ...[
          [
            'Banu Hashim',
            'The Prophet\'s clan. Custodians of Zamzam. Known for nobility and generosity.',
            'بنو هاشم',
            'عشيرة النبي ﷺ. حُماة بئر زمزم. عُرفوا بالنُّبل والكرم.',
          ],
          [
            'Banu Umayya',
            'Powerful Qurayshi clan. Abu Sufyan was from this clan. Later became the Umayyad caliphs.',
            'بنو أمية',
            'عشيرة قرشية قوية. كان أبو سفيان منها. أصبحوا فيما بعد الخلفاء الأمويين.',
          ],
          [
            'Banu Makhzum',
            'Warrior clan of Quraysh. Khalid ibn al-Walid was from Banu Makhzum.',
            'بنو مخزوم',
            'عشيرة محاربة من قريش. كان خالد بن الوليد منها.',
          ],
          [
            'Banu Asad',
            'Another Qurayshi clan connected to several prominent companions.',
            'بنو أسد',
            'عشيرة قرشية أخرى ارتبطت بعدد من الصحابة البارزين.',
          ],
          [
            'Banu Zuhrah',
            'Clan of Aminah, the Prophet\'s ﷺ mother. Abd al-Rahman ibn Awf ؓ was from here.',
            'بنو زهرة',
            'عشيرة آمنة، والدة النبي ﷺ. كان عبد الرحمن بن عوف ؓ منها.',
          ],
          [
            'Banu Taym',
            'Clan of Abu Bakr al-Siddiq ؓ.',
            'بنو تيم',
            'عشيرة أبي بكر الصديق ؓ.',
          ],
          [
            'Banu Adi',
            'Clan of Umar ibn al-Khattab ؓ.',
            'بنو عدي',
            'عشيرة عمر بن الخطاب ؓ.',
          ],
        ].asMap().entries.map(
          (e) => _InfoCard(
            title: isAr ? e.value[2] : CoursePacks.phrase(lang, e.value[0]),
            body: isAr ? e.value[3] : CoursePacks.phrase(lang, e.value[1]),
          ).animate(delay: (e.key * 40).ms).fadeIn(),
        ),

        _SubTitle(t(lang, 'majorTribesMadinahAnsar')),
        ...[
          [
            'Banu Aws',
            'One of the two main tribes of Madinah. They were among the Ansar who welcomed the Prophet ﷺ.',
            'بنو الأوس',
            'إحدى القبيلتين الرئيسيتين في المدينة. كانوا من الأنصار الذين رحّبوا بالنبي ﷺ.',
          ],
          [
            'Banu Khazraj',
            'The larger of the two main Madinan tribes. Many leading Ansar companions were from here.',
            'بنو الخزرج',
            'الأكبر من القبيلتين الرئيسيتين في المدينة. كان كثير من كبار الصحابة الأنصار منها.',
          ],
        ].map(
          (d) => _InfoCard(
            title: isAr ? d[2] : CoursePacks.phrase(lang, d[0]),
            body: isAr ? d[3] : CoursePacks.phrase(lang, d[1]),
          ),
        ),

        _SubTitle(t(lang, 'jewishTribesMadinah')),
        ...[
          [
            "Banu Qaynuqa'",
            'Exiled from Madinah after breaking the treaty following Badr.',
            'بنو قينقاع',
            'أُجلوا عن المدينة بعد نقض العهد إثر غزوة بدر.',
          ],
          [
            'Banu Nadir',
            'Exiled from Madinah in 4 AH for plotting against the Prophet ﷺ.',
            'بنو النضير',
            'أُجلوا عن المدينة في السنة الرابعة للهجرة لتدبيرهم مؤامرة ضد النبي ﷺ.',
          ],
          [
            'Banu Qurayza',
            'Broke their covenant during the Battle of the Trench.',
            'بنو قريظة',
            'نقضوا عهدهم خلال غزوة الخندق.',
          ],
        ].map(
          (d) => _InfoCard(
            title: isAr ? d[2] : CoursePacks.phrase(lang, d[0]),
            body: isAr ? d[3] : CoursePacks.phrase(lang, d[1]),
          ),
        ),
      ],
    );
  }
}

class _LineageCard extends StatelessWidget {
  final String lang;
  const _LineageCard({required this.lang});

  @override
  Widget build(BuildContext context) {
    const arChain = [
      'محمد ﷺ',
      'عبد الله (الأب)',
      'عبد المطلب (الجد)',
      'هاشم (الجد الأكبر)',
      'عبد مناف',
      'قصي',
      'كلاب ← مرة ← كعب ← لؤي ← غالب ← فهر (قريش)',
      '... ← كنانة ← خزيمة ← مدركة ← إلياس ← مضر ← نزار ← معد ← عدنان',
      '... ← إبراهيم ؑ',
    ];
    const enChain = [
      'Muhammad ﷺ',
      'Abdullah (father)',
      'Abd al-Muttalib (grandfather)',
      'Hashim (great-grandfather)',
      'Abd Manaf',
      'Qusayy',
      'Kilab → Murrah → Ka\'b → Luayy → Ghalib → Fihr (Quraysh)',
      '... → Kinanah → Khuzaymah → Mudrika → Ilyas → Mudar → Nizar → Ma\'add → Adnan',
      '... → Ibrahim ؑ',
    ];
    // fa/ur readers know the Arabic names; show them rather than Latin
    // transliterations when the language pack has no translation of a line.
    final chain = lang == 'ar'
        ? arChain
        : [
            for (var i = 0; i < enChain.length; i++)
              () {
                final tr = CoursePacks.phrase(lang, enChain[i]);
                return (tr == enChain[i] && (lang == 'fa' || lang == 'ur'))
                    ? arChain[i]
                    : tr;
              }(),
          ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        children: chain.asMap().entries.map((e) {
          final isFirst = e.key == 0;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isFirst ? AppColors.gold : AppColors.textReadable,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (e.key < chain.length - 1)
                    Container(width: 1, height: 24, color: AppColors.border),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    e.value,
                    style: TextStyle(
                      color: isFirst ? AppColors.gold : AppColors.textSecondary,
                      fontSize: isFirst ? 14 : 12,
                      fontWeight: isFirst ? FontWeight.w700 : FontWeight.w400,
                      height: 1.3,
                    ),
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ── Shared cards ──────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? body;
  final String? tag;
  final Color? accentColor;

  const _InfoCard({
    required this.title,
    this.subtitle,
    this.body,
    this.tag,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (tag != null)
                Container(
                  constraints: const BoxConstraints(maxWidth: 110),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tag!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.textReadable,
                      fontSize: 10,
                    ),
                  ),
                ),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              style: TextStyle(
                color: AppColors.textOn(accentColor ?? AppColors.gold),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(
              body!,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final String title;
  final String body;
  const _NoteCard(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.goldFaded,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: AppColors.gold, size: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: AppColors.goldText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
