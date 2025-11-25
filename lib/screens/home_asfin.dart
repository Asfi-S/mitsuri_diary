import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import 'entry_lumin.dart';
import 'settings_cyra.dart';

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

  @override
  void initState() {
    super.initState();
    _loadChronicles();
  }

  Future<void> _loadChronicles() async {
    final list = AsfinMemory.getAll();
    setState(() {
      _entries = list.reversed.toList();
      _loading = false;
    });
  }

  Future<void> _openNewEntry() async {
    final saved = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EntryLumin()),
    );

    if (saved == true) await _loadChronicles();
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsCyra(
          onChangeLanguage: widget.onChangeLanguage,
        ),
      ),
    );
    await _loadChronicles();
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

      floatingActionButton: SizedBox(
        width: 72,
        height: 72,
        child: FloatingActionButton(
          onPressed: _openNewEntry,
          backgroundColor: const Color(0xFFE91E63),
          foregroundColor: Colors.white,
          child: const Icon(Icons.add_rounded, size: 38),
          shape: const CircleBorder(),
          tooltip: t.newEntry,
        ),
      ),

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadChronicles,
        color: theme.colorScheme.primary,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          children: [
            _buildHeader(theme, isDark, t),
            const SizedBox(height: 16),
            ..._entries.map((e) => _buildEntryCard(e, theme, t)),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader(ThemeData theme, bool isDark, AppLocalizations t) {
    final text = _entries.isEmpty ? t.emptyList : t.luminRecords;

    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_rounded,
            size: 42,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 23,
              fontWeight: FontWeight.w600,
              fontFamily: "MitsuriFont",
              color: isDark ? Colors.pink[100] : const Color(0xFF7B1FA2),
            ),
          ),
        ],
      ),
    );
  }

  // ENTRY CARD
  Widget _buildEntryCard(
      DiaryEntry entry, ThemeData theme, AppLocalizations t) {
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      color: isDark
          ? Colors.purple.shade900.withOpacity(0.3)
          : Colors.pink.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () async {
          final updated = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EntryLumin(existing: entry)),
          );
          if (updated == true) await _loadChronicles();
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(Icons.auto_awesome_rounded,
                    color: Colors.pinkAccent),
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.pink[100] : Colors.purple[800],
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      entry.body.isEmpty ? "..." : entry.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.pink[50] : Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "${t.createdAt}: ${entry.bornAtFormatted(context)}",
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                    Text(
                      "${t.updatedAt}: ${entry.tunedAtFormatted(context)}",
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(Icons.delete_forever_rounded,
                    color: Colors.redAccent),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(t.clearAllTitle),
                      content: Text(t.clearAllWarning),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: Text(t.cancel),
                        ),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: Text(t.delete),
                        ),
                      ],
                    ),
                  );

                  if (ok == true) {
                    await AsfinMemory.delete(entry.luminId);
                    await _loadChronicles();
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
