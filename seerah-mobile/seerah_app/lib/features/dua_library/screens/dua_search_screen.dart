import 'package:flutter/material.dart' hide Text;
import 'package:seerah_app/core/widgets/localized_text.dart';

import '../../../core/theme/app_colors.dart';
import '../data/dua_entries.dart';
import '../models/dua_library_models.dart';
import 'dua_entry_detail_screen.dart';

/// Simple title/source substring search across every seeded [DuaEntry].
/// Intentionally searches English title + source only for now — searching
/// translated text too is a follow-up once more languages are verified.
class DuaSearchScreen extends StatefulWidget {
  const DuaSearchScreen({super.key});

  @override
  State<DuaSearchScreen> createState() => _DuaSearchScreenState();
}

class _DuaSearchScreenState extends State<DuaSearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final results = q.isEmpty
        ? const <DuaEntry>[]
        : kDuaEntries
              .where(
                (e) =>
                    e.title.toLowerCase().contains(q) ||
                    e.source.toLowerCase().contains(q),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            hintText: 'Search du\u2019as\u2026',
            border: InputBorder.none,
          ),
        ),
      ),
      body: q.isEmpty
          ? Center(
              child: Text(
                'Start typing to search',
                style: TextStyle(color: AppColors.textMuted),
              ),
            )
          : results.isEmpty
          ? Center(
              child: Text(
                'No matches yet \u2014 we\u2019re still building out the full '
                'collection.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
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
                    title: Text(e.title),
                    subtitle: Text(
                      e.source,
                      style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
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
