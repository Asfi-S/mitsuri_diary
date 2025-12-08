import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../screens/entry_lumin.dart';

class DiarySearchDelegate extends SearchDelegate {

  final List<DiaryEntry> entries;

  DiarySearchDelegate(this.entries);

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
    final result = entries.where(
          (e) => e.chronicleText.toLowerCase().contains(query.toLowerCase()) ||
          e.tags.any((t)=> t.toLowerCase().contains(query.toLowerCase())),
    ).toList();

    return ListView(
      children: result.map((e) {
        return ListTile(
          title: Text(e.title),
          subtitle: Text(e.body,maxLines: 2,overflow: TextOverflow.ellipsis),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_)=> EntryLumin(existing: e)),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) => buildResults(context);
}
