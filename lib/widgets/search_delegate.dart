import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../screens/entry_lumin.dart';

/// Пошук по тексту й тегах. Читає записи напряму з бази й слухає зміни,
/// тож результати актуальні навіть після редагування запису з пошуку.
class DiarySearchDelegate extends SearchDelegate<void> {
  DiarySearchDelegate();

  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(
      icon: const Icon(Icons.clear),
      onPressed: () => query = '',
    )
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
    icon: const Icon(Icons.arrow_back),
    onPressed: () => close(context, null),
  );

  @override
  Widget buildResults(BuildContext context) {
    return ValueListenableBuilder<Box<DiaryEntry>>(
      valueListenable: AsfinMemory.notesBox!.listenable(),
      builder: (context, box, _) {
        final q = query.toLowerCase();
        final result = AsfinMemory.getAll().where(
              (e) => e.chronicleText.toLowerCase().contains(q) ||
              e.tags.any((t) => t.toLowerCase().contains(q)),
        ).toList();

        return ListView.builder(
          itemCount: result.length,
          itemBuilder: (context, i) {
            final e = result[i];
            return ListTile(
              title: Text(e.title),
              subtitle: Text(e.body, maxLines: 2, overflow: TextOverflow.ellipsis),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => EntryLumin(existing: e)),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) => buildResults(context);
}
