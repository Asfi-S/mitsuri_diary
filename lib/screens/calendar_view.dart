import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import 'entry_lumin.dart';

class CalendarView extends StatefulWidget {
  const CalendarView({super.key});

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView> {
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  late Map<DateTime, List<DiaryEntry>> _events;

  @override
  void initState() {
    super.initState();
    _generateEvents();
  }

  /// Групуємо записи по даті (YYYY-MM-DD)
  void _generateEvents() {
    List<DiaryEntry> all = AsfinMemory.getAll();

    Map<DateTime, List<DiaryEntry>> map = {};

    for (var e in all) {
      final day = DateTime(e.bornAt.year, e.bornAt.month, e.bornAt.day);
      map.putIfAbsent(day, () => []);
      map[day]!.add(e);
    }

    _events = map;
  }

  List<DiaryEntry> _entriesOf(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _events[key] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text("Календар записів")),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2020),
            lastDay: DateTime(2100),
            focusedDay: _focused,
            selectedDayPredicate: (d) => isSameDay(d, _selected),
            calendarFormat: CalendarFormat.month,
            eventLoader: (day) => _entriesOf(day),

            calendarStyle: CalendarStyle(
              markerDecoration: BoxDecoration(
                color: Colors.pinkAccent,
                shape: BoxShape.circle,
              ),
              markersAlignment: Alignment.bottomCenter,
              todayDecoration: BoxDecoration(
                color: Colors.pinkAccent.withOpacity(.4),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Colors.pinkAccent,
                shape: BoxShape.circle,
              ),
            ),

            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selected = selectedDay;
                _focused = focusedDay;
              });
            },
          ),

          const SizedBox(height: 10),
          if (_selected != null)
            Expanded(
              child: ListView(
                children: _entriesOf(_selected!).map((entry) {
                  return ListTile(
                    title: Text(entry.title),
                    subtitle: Text(entry.body.isEmpty ? "..." : entry.body),
                    trailing: Text(
                      ['😢','🙁','😐','🙂','😊','🤩'][entry.mood],
                      style: const TextStyle(fontSize: 20),
                    ),
                    onTap: () async {
                      final updated = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EntryLumin(existing: entry),
                        ),
                      );
                      if (updated == true) {
                        setState(() => _generateEvents());
                      }
                    },
                  );
                }).toList(),
              ),
            )
          else
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text("Вибери день 📅"),
            ),
        ],
      ),
    );
  }
}
