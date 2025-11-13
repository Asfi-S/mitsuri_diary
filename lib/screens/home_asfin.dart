import 'package:flutter/material.dart';

import '../data/asfin_memory.dart';
import '../models/diary_entry.dart';
import 'entry_lumin.dart';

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
    final all = AsfinMemory.getAll();
    setState(() {
      _entries = all.reversed.toList();
      _loading = false;
    });
  }

  Future<void> _openNewEntry() async {
    final created = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EntryLumin()),
    );

    if (created == true) {
      await _loadChronicles();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context);
    final isDark = scheme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mitsuri Diary'),
        centerTitle: true,
        actions: [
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
        color: scheme.colorScheme.primary,
        onRefresh: _loadChronicles,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          children: [
            Center(
              child: Column(
                children: [
                  Icon(
                    Icons.favorite_rounded,
                    size: 70,
                    color: scheme.colorScheme.primary,
                  ),
                  const SizedBox(height: 16),

                  Text(
                    _entries.isEmpty
                        ? "Ласкаво просимо до Mitsuri Diary 💖"
                        : "Ваші Люмінарні Записи",
                    style: scheme.textTheme.titleMedium?.copyWith(
                      color: isDark
                          ? Colors.pink[100]
                          : const Color(0xFF7B1FA2),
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
                    "© 2025 Asfinian Studio",
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),

            ..._entries.map((e) => _buildEntryCard(e, scheme)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryCard(DiaryEntry entry, ThemeData scheme) {
    final isDark = scheme.brightness == Brightness.dark;

    return Card(
      color: isDark
          ? Colors.purple.shade900.withOpacity(0.3)
          : Colors.pink.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        onTap: () async {
          final changed = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => EntryLumin(existing: entry)),
          );

          if (changed == true) {
            await _loadChronicles();
          }
        },

        leading: const Icon(
          Icons.auto_awesome_rounded,
          color: Colors.pinkAccent,
        ),

        title: Text(
          entry.chronicleText.split('\n').first.isEmpty
              ? "Без назви"
              : entry.chronicleText.split('\n').first,
          style: TextStyle(
            color: isDark ? Colors.pink[100] : Colors.purple[800],
            fontWeight: FontWeight.bold,
          ),
        ),

        subtitle: Text(
          entry.chronicleText,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isDark ? Colors.pink[50] : Colors.black87,
          ),
        ),
      ),
    );
  }
}
