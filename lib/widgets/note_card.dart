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
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔹 Заголовок
              Text(
                entry.title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.pink[100] : Colors.purple[800],
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 4),

              // 🔹 Опис (2 рядки)
              Text(
                entry.body.isEmpty ? entry.title : entry.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),

              // 🏷 Теги (додаємо тут)
              if (entry.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: entry.tags.map((t) {
                    return Chip(
                      label: Text("#$t"),
                      visualDensity: VisualDensity.compact,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
