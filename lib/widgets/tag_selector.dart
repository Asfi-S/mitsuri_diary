import 'package:flutter/material.dart';

class TagSelector extends StatelessWidget {
  final List<String> allTags;
  final List<String> selected;
  final ValueChanged<List<String>> onChanged;

  const TagSelector({
    super.key,
    required this.allTags,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: allTags.map((tag) {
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
      }).toList(),
    );
  }
}
