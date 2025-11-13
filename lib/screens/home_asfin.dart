import 'package:flutter/material.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import 'entry_lumin.dart';
import 'settings_cyra.dart';

class HomeAsfin extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const HomeAsfin({super.key, required this.onToggleTheme});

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
      MaterialPageRoute(builder: (_) => const SettingsCyra()),
    );
    await _loadChronicles();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mitsuri Diary'),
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

      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadChronicles,
        color: theme.colorScheme.primary,
        child: ListView(
          padding: const EdgeInsets.symmetric(
              horizontal: 24, vertical: 32),
          children: [
            _buildHeader(theme, isDark),
            const SizedBox(height: 16),
            ..._entries.map((e) => _buildEntryCard(e, theme)),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HEADER
  // ---------------------------------------------------------------------------

  Widget _buildHeader(ThemeData theme, bool isDark) {
    return Column(
      children: [
        Icon(Icons.favorite_rounded,
            size: 70, color: theme.colorScheme.primary),

        const SizedBox(height: 16),

        Text(
          _entries.isEmpty
              ? "Ласкаво просимо до Mitsuri Diary 💖"
              : "Ваші Люмінарні Записи",
          style: theme.textTheme.titleMedium?.copyWith(
            color:
            isDark ? Colors.pink[100] : const Color(0xFF7B1FA2),
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: 22),

        ElevatedButton.icon(
          onPressed: _openNewEntry,
          icon: const Icon(Icons.add_rounded),
          label: const Text("Створити запис"),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE91E63),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
                horizontal: 22, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),

        const SizedBox(height: 36),

        Text(
          "© 2025 Asfinian Studio™",
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.black54,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // ENTRY CARD
  // ---------------------------------------------------------------------------

  Widget _buildEntryCard(DiaryEntry entry, ThemeData theme) {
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
            MaterialPageRoute(
              builder: (_) => EntryLumin(existing: entry),
            ),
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
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: Colors.pinkAccent,
                ),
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
                        color: isDark
                            ? Colors.pink[100]
                            : Colors.purple[800],
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      entry.body.isEmpty ? "..." : entry.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? Colors.pink[50]
                            : Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Створено: ${entry.bornAtFormatted}",
                      style: TextStyle(
                        fontSize: 11,
                        color:
                        isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                    Text(
                      "Оновлено: ${entry.tunedAtFormatted}",
                      style: TextStyle(
                        fontSize: 11,
                        color:
                        isDark ? Colors.white54 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                icon: const Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.redAccent,
                ),
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Видалити запис?"),
                      content: const Text("Це незворотна дія."),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Скасувати"),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text("Видалити"),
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
