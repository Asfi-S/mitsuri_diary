// lib/widgets/note_card.dart

import 'package:flutter/material.dart';
import '../models/diary_entry.dart';

class NoteCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onTap;

  const NoteCard({super.key, required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: isDark
          ? Colors.purple.shade900.withOpacity(0.3)
          : Colors.pink.shade50,
      elevation: 2,
      child: ListTile(
        onTap: onTap,
        title: Text(
          entry.chronicleText.split('\n').first,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.pink[100] : Colors.purple[800],
          ),
        ),
        subtitle: Text(
          entry.chronicleText,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        leading: const Icon(Icons.auto_awesome, color: Colors.pinkAccent),
      ),
    );
  }
}
