import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../l10n/app_localizations.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import '../services/trash_service.dart';
import 'entry_lumin.dart';
import 'settings_cyra.dart';

// 🆕 календар
import 'calendar_view.dart';
import 'mood_stats.dart';

// 🆕 пошук
import '../widgets/search_delegate.dart';

class HomeAsfin extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final Function(Locale) onChangeLanguage;

  const HomeAsfin({
    super.key,
    required this.onToggleTheme,
    required this.onChangeLanguage,
  });

  @override
  State<HomeAsfin> createState() => _HomeAsfinState();
}

class _HomeAsfinState extends State<HomeAsfin> {
  String? _activeTag;

  @override
  void initState() {
    super.initState();
    if (AsfinMemory.recoveredFromCorruption) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(AppLocalizations.of(context)!.storageRecovered),
          duration: const Duration(seconds: 10),
        ));
      });
    }
  }

  /// Порядок: закріплені → з майбутнім нагадуванням (найближчі першими) → новіші.
  /// Нагадування, що вже минули, більше не тримають запис угорі.
  List<DiaryEntry> _sorted(Iterable<DiaryEntry> values) {
    final now = DateTime.now();
    bool upcoming(DiaryEntry e) => e.remindAt != null && e.remindAt!.isAfter(now);

    return values.toList()
      ..sort((a, b) {
        // 1) Pinned on top
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;

        // 2) Upcoming reminders first, nearest first
        final ua = upcoming(a), ub = upcoming(b);
        if (ua != ub) return ua ? -1 : 1;
        if (ua && ub) return a.remindAt!.compareTo(b.remindAt!);

        // 3) Default: newest first
        return b.bornAt.compareTo(a.bornAt);
      });
  }

  Widget _buildTagFilter(List<String> list, String? activeTag, AppLocalizations t) {
    if (list.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
        children: [
          ChoiceChip(
            label: Text(t.all),
            selected: activeTag == null,
            onSelected: (_) => setState(() => _activeTag = null),
          ),
          const SizedBox(width: 8),
          ...list.map((tag) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text("#$tag"),
              selected: activeTag == tag,
              onSelected: (_) => setState(() => _activeTag = tag),
            ),
          ))
        ],
      ),
    );
  }

  // Список оновлюється сам через box.listenable() — ручні перезавантаження не потрібні
  void _openNewEntry() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EntryLumin()),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsCyra(onChangeLanguage: widget.onChangeLanguage),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.homeTitle),
        centerTitle: true,
        actions: [

          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(
                context: context,
                delegate: DiarySearchDelegate(),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalendarView()),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.insights_rounded),
            tooltip: t.moodStats,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MoodStats()),
            ),
          ),

          IconButton(
            onPressed: _openSettings,
            icon: const Icon(Icons.settings_rounded),
          ),
          IconButton(
            onPressed: widget.onToggleTheme,
            icon: Icon(
              isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: _openNewEntry,
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        shape: const CircleBorder(),
        tooltip: t.newEntry,
        child: const Icon(Icons.add_rounded, size: 36),
      ),

      body: ValueListenableBuilder<Box<DiaryEntry>>(
        valueListenable: AsfinMemory.notesBox!.listenable(),
        builder: (context, box, _) {
          final entries = _sorted(AsfinMemory.live(box.values));

          final tags = <String>{for (final e in entries) ...e.tags}.toList();
          // Якщо активний тег зник (запис видалено) — показуємо всі
          final activeTag = tags.contains(_activeTag) ? _activeTag : null;
          final filtered = activeTag == null
              ? entries
              : entries.where((e) => e.tags.contains(activeTag)).toList();

          const headerCount = 4;
          return RefreshIndicator(
            onRefresh: () async => setState(() {}),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 100),
              itemCount: headerCount + filtered.length,
              itemBuilder: (context, i) {
                switch (i) {
                  case 0:
                    return const SizedBox(height: 24);
                  case 1:
                    return _buildHeader(entries.isEmpty, isDark, t);
                  case 2:
                    return _buildTagFilter(tags, activeTag, t);
                  case 3:
                    return const SizedBox(height: 8);
                }
                return _buildEntryCard(filtered[i - headerCount], theme, t);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isEmpty, bool isDark, AppLocalizations t) {
    return Center(
      child: Text(
        isEmpty ? t.emptyList : t.luminRecords,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          fontFamily: "MitsuriFont",
          color: isDark ? Colors.pink[100] : const Color(0xFF7B1FA2),
        ),
      ),
    );
  }

  Widget _buildEntryCard(DiaryEntry entry, ThemeData theme, AppLocalizations t) {
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: isDark ? Colors.purple.shade900.withValues(alpha: 0.35) : Colors.pink.shade50,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EntryLumin(existing: entry)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              IconButton(
                icon: Icon(
                  entry.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
                  color: entry.isPinned ? Colors.amber : Colors.grey,
                ),
                tooltip: t.pin,
                onPressed: () => AsfinMemory.save(entry.copyWith(isPinned: !entry.isPinned)),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      children: [
                        Expanded(
                          child: Text(entry.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.pink[100] : Colors.purple[900],
                              )),
                        ),
                        if (entry.remindAt != null)
                          const Icon(Icons.alarm, size: 16, color: Colors.pinkAccent),
                      ],
                    ),

                    const SizedBox(height: 4),
                    Text(entry.body.isEmpty ? "..." : entry.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: isDark ? Colors.pink[50] : Colors.black87)),

                    const SizedBox(height: 6),
                    Text("${t.mood}: ${moodEmoji(entry.mood)}",
                        style: TextStyle(color: isDark ? Colors.pink[100] : Colors.purple)),

                    const SizedBox(height: 8),
                    Text("${t.createdAt}: ${entry.bornAtFormatted(context)}",
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    Text("${t.updatedAt}: ${entry.tunedAtFormatted(context)}",
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),

                    if (entry.remindAt != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.alarm, size: 14, color: Colors.pinkAccent),
                            const SizedBox(width: 4),
                            Text(
                              t.reminderAt(entry.remindAtFormatted(context)),
                              style: const TextStyle(fontSize: 11, color: Colors.pinkAccent),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                tooltip: t.delete,
                // У кошик, без підтвердження: запис можна повернути кнопкою «Скасувати»
                // або з «Нещодавно видалених» протягом 30 днів
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  await TrashService.trash(entry);
                  messenger
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(
                      content: Text(t.movedToTrash),
                      duration: const Duration(seconds: 6),
                      action: SnackBarAction(
                        label: t.undo,
                        onPressed: () {
                          final current = AsfinMemory.get(entry.luminId);
                          if (current != null && current.isDeleted) {
                            TrashService.restore(current);
                          }
                        },
                      ),
                    ));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
