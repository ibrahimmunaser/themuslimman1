import 'package:flutter/material.dart' hide Text;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/providers/part_provider.dart' show courseLangProvider;
import '../../../core/theme/app_colors.dart';
import '../../../l10n/salah_phrases.dart';
import '../data/dua_citation.dart';
import '../data/dua_entries.dart';
import '../models/dua_library_models.dart';
import 'dua_entry_detail_screen.dart';

/// Title, source, and the verified translation for the selected language.
class DuaSearchScreen extends ConsumerStatefulWidget {
  const DuaSearchScreen({super.key});

  @override
  ConsumerState<DuaSearchScreen> createState() => _DuaSearchScreenState();
}

class _DuaSearchScreenState extends ConsumerState<DuaSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(courseLangProvider);
    final q = _query.trim().toLowerCase();
    final results = q.isEmpty
        ? const <DuaEntry>[]
        : kDuaEntries
              .where(
                (e) =>
                    e.title.toLowerCase().contains(q) ||
                    e.source.toLowerCase().contains(q) ||
                    e.displayTitle(lang).toLowerCase().contains(q),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: translateSalah(lang, 'Search du\u2019as\u2026'),
            hintStyle: TextStyle(color: AppColors.textReadable),
            border: InputBorder.none,
          ),
        ),
      ),
      body: q.isEmpty
          ? Center(
              child: Text(
                'Start typing to search',
                style: TextStyle(color: AppColors.textReadable),
              ),
            )
          : results.isEmpty
          ? Center(
              child: Text(
                'No matches yet \u2014 we\u2019re still building out the full '
                'collection.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textReadable),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: results.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final e = results[i];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: AppColors.border),
                  ),
                  child: ListTile(
                    title: Text(
                      e.displayTitle(lang),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      localizeDuaSource(lang, e.source),
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textReadable,
                      ),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DuaEntryDetailScreen(
                          entries: results,
                          initialIndex: i,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
