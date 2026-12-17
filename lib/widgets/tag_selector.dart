import 'package:flutter/material.dart';

class TagSelector extends StatelessWidget {
  final List<String> allTags;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  /// Якщо задано — в кінці показується чип «+» для створення нового тегу.
  final VoidCallback? onAdd;
  final String? addTooltip;

  const TagSelector({
    super.key,
    required this.allTags,
    required this.selected,
    required this.onChanged,
    this.onAdd,
    this.addTooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        ...allTags.map((tag) {
          final active = selected.contains(tag);
          return ChoiceChip(
            label: Text('#$tag'),
            selected: active,
            onSelected: (_) {
              final newList = List<String>.from(selected);
              if (active) {
                newList.remove(tag);
              } else {
                newList.add(tag);
              }
              onChanged(newList);
            },
          );
        }),
        if (onAdd != null)
          ActionChip(
            avatar: const Icon(Icons.add, size: 18),
            label: const Text('#'),
            tooltip: addTooltip,
            onPressed: onAdd,
          ),
      ],
    );
  }
}
