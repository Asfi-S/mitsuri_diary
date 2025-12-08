import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import 'entry_lumin.dart';
import 'settings_cyra.dart';

// 🆕 календар
import 'calendar_view.dart';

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
  List<DiaryEntry> _entries = [];
  bool _loading = true;

  String? _activeTag;

  // 🔍 search
  String _query = "";
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadChronicles();
  }

  Future<void> _loadChronicles() async {
    final list = AsfinMemory.getAll();
    setState(() {
      _entries = list.reversed.toList()
        ..sort((a, b) =>
            (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0)); // 📌 pinned first ✔ FIX
      _loading = false;
    });
  }

  List<DiaryEntry> get _filteredEntries {
    if (_activeTag == null) return _entries;
    return _entries.where((e) => e.tags.contains(_activeTag)).toList();
  }

  Widget _buildTagFilter(BuildContext context) {
    final tags = <String>{};
    for (var e in _entries) tags.addAll(e.tags);

    final list = tags.toList();
    if (list.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        children: [
          ChoiceChip(
            label: const Text("Усі"),
            selected: _activeTag == null,
            onSelected: (_) => setState(() => _activeTag = null),
          ),
          const SizedBox(width: 8),
          ...list.map((tag) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text("#$tag"),
              selected: _activeTag == tag,
              onSelected: (_) => setState(() => _activeTag = tag),
            ),
          )),
        ],
      ),
    );
  }

  Future<void> _openNewEntry() async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EntryLumin()),
    );
    if (saved == true) _loadChronicles();
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsCyra(onChangeLanguage: widget.onChangeLanguage),
      ),
    );
    _loadChronicles();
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
                delegate: DiarySearchDelegate(_entries),
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CalendarView()));
            },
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
        child: const Icon(Icons.add_rounded, size: 36),
        shape: const CircleBorder(),
        tooltip: t.newEntry,
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadChronicles,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: [
            const SizedBox(height: 24),
            _buildHeader(theme, isDark, t),
            _buildTagFilter(context),
            const SizedBox(height: 8),
            ..._filteredEntries.map((e) => _buildEntryCard(e, theme, t)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDark, AppLocalizations t) {
    return Center(
      child: Text(
        _entries.isEmpty ? t.emptyList : t.luminRecords,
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
      color: isDark ? Colors.purple.shade900.withOpacity(0.35) : Colors.pink.shade50,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),

      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final updated = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EntryLumin(existing: entry)),
          );
          if (updated == true) _loadChronicles();
        },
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
                onPressed: () async {
                  final updated = entry.copyWith(isPinned: !entry.isPinned);
                  await AsfinMemory.save(updated);
                  _loadChronicles();
                },
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(entry.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.pink[100] : Colors.purple[900],
                        )),

                    const SizedBox(height: 4),
                    Text(entry.body.isEmpty ? "..." : entry.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: isDark ? Colors.pink[50] : Colors.black87)),

                    const SizedBox(height: 6),
                    Text("Mood: ${['😢','🙁','😐','🙂','😊','🤩'][entry.mood]}",
                        style: TextStyle(color: isDark ? Colors.pink[100] : Colors.purple)),

                    const SizedBox(height: 8),
                    Text("${t.createdAt}: ${entry.bornAtFormatted(context)}",
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                    Text("${t.updatedAt}: ${entry.tunedAtFormatted(context)}",
                        style: TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(t.clearAllTitle),
                        content: Text(t.clearAllWarning),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
                          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
                        ],
                      ));

                  if (ok == true) {
                    await AsfinMemory.delete(entry.luminId);
                    _loadChronicles();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
