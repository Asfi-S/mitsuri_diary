import 'package:flutter/material.dart';
import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';

class MoodStats extends StatelessWidget {
  const MoodStats({super.key});

  @override
  Widget build(BuildContext context) {
    final List<DiaryEntry> list = AsfinMemory.getAll();
    final counts = List.filled(6, 0);
    for (final e in list) {
      counts[e.mood.clamp(0, 5)]++;
    }

    const emojis = moodEmojis;

    return Scaffold(
      appBar: AppBar(title: Text("Mood Stats")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: List.generate(6, (i)=>
              ListTile(
                leading: Text(emojis[i], style: TextStyle(fontSize:26)),
                title: LinearProgressIndicator(
                  value: list.isEmpty ? 0 : counts[i] / list.length,
                  minHeight: 10,
                ),
                trailing: Text("${counts[i]}"),
              )
          ),
        ),
      ),
    );
  }
}
