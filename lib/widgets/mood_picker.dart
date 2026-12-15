import 'package:flutter/material.dart';
import '../models/diary_entry.dart';

class MoodPicker extends StatelessWidget {
  final int mood;
  final ValueChanged<int> onChanged;

  const MoodPicker({super.key, required this.mood, required this.onChanged});

  static const emojis = moodEmojis;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: List.generate(emojis.length, (i) {
        final selected = i == mood;
        return GestureDetector(
          onTap: ()=> onChanged(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: selected ? Colors.pinkAccent.withValues(alpha: .3) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected ? Colors.pinkAccent : Colors.grey,
                  width: selected ? 2 : 1,
                )
            ),
            child: Text(emojis[i], style: const TextStyle(fontSize: 26)),
          ),
        );
      }),
    );
  }
}
