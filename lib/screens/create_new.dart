import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../widgets/tag_selector.dart';

class CreateNew extends StatefulWidget {
  const CreateNew({super.key});

  @override
  State<CreateNew> createState() => _CreateNewState();
}

class _CreateNewState extends State<CreateNew> {
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();

  bool _saving = false;

  // 🆕 вибрані теги
  List<String> _selectedTags = [];

  // 🏷 список доступних тегів
  final List<String> _allTags = const [
    'life',
    'study',
    'work',
    'idea',
    'dream',
    'love',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    if (title.isEmpty && content.isEmpty) return;

    setState(() => _saving = true);

    final now = DateTime.now();

    // 🔥 формуємо один текст (title + body)
    final fullText = content.isEmpty ? title : "$title\n$content";

    final entry = DiaryEntry(
      luminId: now.millisecondsSinceEpoch.toString(),
      chronicleText: fullText,
      bornAt: now,
      tunedAt: now,
      tags: _selectedTags, // 🆕 Збереження тегів
    );

    await AsfinMemory.save(entry);

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Новий запис")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Назва
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Заголовок",
              ),
            ),

            const SizedBox(height: 12),

            // 🔹 Контент
            Expanded(
              child: TextField(
                controller: _contentController,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: "Пиши свої думки тут...",
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 🏷 Теги
            Text("Теги", style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),

            TagSelector(
              allTags: _allTags,
              selected: _selectedTags,
              onChanged: (tags) => setState(() => _selectedTags = tags),
            ),

            const SizedBox(height: 16),

            // 💾 Зберегти
            ElevatedButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text("Зберегти"),
            ),
          ],
        ),
      ),
    );
  }
}
