import 'package:flutter/material.dart';

class MoodPicker extends StatelessWidget {
  final int mood;
  final ValueChanged<int> onChanged;

  MoodPicker({required this.mood, required this.onChanged});

  final emojis = const ['😢','🙁','😐','🙂','😊','🤩'];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: List.generate(emojis.length, (i) {
        final selected = i == mood;
        return GestureDetector(
          onTap: ()=> onChanged(i),
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: selected ? Colors.pinkAccent.withOpacity(.3) : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected ? Colors.pinkAccent : Colors.grey,
                  width: selected ? 2 : 1,
                )
            ),
            child: Text(emojis[i], style: TextStyle(fontSize: 26)),
          ),
        );
      }),
    );
  }
}
