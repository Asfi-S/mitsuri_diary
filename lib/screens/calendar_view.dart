import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../l10n/app_localizations.dart';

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

  bool _isFuture(DateTime day) {
    final now = DateTime.now();
    return DateTime(
      day.year,
      day.month,
      day.day,
    ).isAfter(DateTime(now.year, now.month, now.day));
  }

  /// Групуємо записи по даті (YYYY-MM-DD)
  Map<DateTime, List<DiaryEntry>> _groupByDay(Iterable<DiaryEntry> all) {
    final map = <DateTime, List<DiaryEntry>>{};
    for (final e in all) {
      final day = DateTime(e.bornAt.year, e.bornAt.month, e.bornAt.day);
      (map[day] ??= []).add(e);
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.calendarTitle)),
      // Події перераховуються автоматично при будь-якій зміні в базі
      body: ValueListenableBuilder<Box<DiaryEntry>>(
        valueListenable: AsfinMemory.notesBox!.listenable(),
        builder: (context, box, _) {
          final events = _groupByDay(AsfinMemory.getAll());
          List<DiaryEntry> entriesOf(DateTime day) =>
              events[DateTime(day.year, day.month, day.day)] ?? const [];

          return _buildBody(t, entriesOf);
        },
      ),
    );
  }

  Widget _buildBody(
    AppLocalizations t,
    List<DiaryEntry> Function(DateTime) entriesOf,
  ) {
    return Column(
      children: [
        TableCalendar(
          firstDay: DateTime(2020),
          lastDay: DateTime(2100),
          focusedDay: _focused,
          selectedDayPredicate: (d) => isSameDay(d, _selected),
          calendarFormat: CalendarFormat.month,
          eventLoader: (day) => entriesOf(day),

          calendarStyle: CalendarStyle(
            markerDecoration: BoxDecoration(
              color: Colors.pinkAccent,
              shape: BoxShape.circle,
            ),
            markersAlignment: Alignment.bottomCenter,
            todayDecoration: BoxDecoration(
              color: Colors.pinkAccent.withValues(alpha: .4),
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
              children: [
                // ➕ Запис на вибраний день (лише минуле або сьогодні)
                if (!_isFuture(_selected!))
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: TextButton.icon(
                        icon: const Icon(Icons.add_rounded),
                        label: Text(t.newEntryForDay),
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EntryLumin(
                              initialDate: DateTime(
                                _selected!.year,
                                _selected!.month,
                                _selected!.day,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ...entriesOf(_selected!).map((entry) {
                  return ListTile(
                    title: Text(entry.title),
                    subtitle: Text(entry.body.isEmpty ? "..." : entry.body),
                    trailing: Text(
                      moodEmoji(entry.mood),
                      style: const TextStyle(fontSize: 20),
                    ),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EntryLumin(existing: entry),
                      ),
                    ),
                  );
                }),
              ],
            ),
          )
        else
          Padding(padding: const EdgeInsets.all(20), child: Text(t.pickDay)),
      ],
    );
  }
}
