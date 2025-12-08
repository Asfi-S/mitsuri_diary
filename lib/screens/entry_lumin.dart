import 'package:flutter/material.dart';

// локалізації
import '../l10n/app_localizations.dart';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../utils/date_format.dart';

// 🆕 додаємо
import '../widgets/tag_selector.dart';
import '../widgets/mood_picker.dart'; // <<< створимо нижче

class EntryLumin extends StatefulWidget {
  final DiaryEntry? existing;

  const EntryLumin({super.key, this.existing});

  @override
  State<EntryLumin> createState() => _EntryLuminState();
}

class _EntryLuminState extends State<EntryLumin> {
  final _form = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _textCtrl = TextEditingController();

  bool _saving = false;

  // 🆕 теги
  List<String> _selectedTags = [];

  // 🆕 MOOD (0-5)
  int _mood = 3; // default🙂

  // 🏷 список доступних тегів (розширюй вільно)
  final List<String> _allTags = const [
    'life', 'study', 'work', 'idea', 'dream', 'love', 'personal', 'important'
  ];

  @override
  void initState() {
    super.initState();

    if (widget.existing != null) {
      final raw = widget.existing!.chronicleText;
      final parts = raw.split('\n');

      _titleCtrl.text = parts.isNotEmpty ? parts.first.trim() : "";
      _textCtrl.text = parts.length > 1 ? parts.sublist(1).join("\n").trim() : "";

      // 🏷 відновлюємо теги
      _selectedTags = List<String>.from(widget.existing!.tags);

      // 🧠 mood
      _mood = widget.existing!.mood;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final now = DateTime.now();
      final title = _titleCtrl.text.trim();
      final body = _textCtrl.text.trim();
      final combined = "$title\n$body";

      DiaryEntry entry;

      if (widget.existing == null) {
        entry = DiaryEntry(
          luminId: now.millisecondsSinceEpoch.toString(),
          chronicleText: combined,
          bornAt: now,
          tunedAt: now,
          tags: _selectedTags,
          mood: _mood,
        );
      } else {
        entry = widget.existing!.copyWith(
          chronicleText: combined,
          tunedAt: now,
          tags: _selectedTags,
          mood: _mood,
        );
      }

      await AsfinMemory.save(entry);

      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isEditing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? t.editEntry : t.newEntry)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (isEditing) ...[
              Text("${t.createdAt}: ${AsfinDate.format(widget.existing!.bornAt)}",
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (widget.existing!.tunedAt != widget.existing!.bornAt)
                Text("${t.updatedAt}: ${AsfinDate.format(widget.existing!.tunedAt)}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 10),
            ],

            Expanded(
              child: Form(
                key: _form,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: InputDecoration(labelText: t.createTitleHint),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? t.titleRequired
                          : null,
                    ),

                    const SizedBox(height: 12),

                    Expanded(
                      child: TextFormField(
                        controller: _textCtrl,
                        decoration: InputDecoration(labelText: t.createContentHint),
                        maxLines: null,
                        expands: true,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? t.contentRequired
                            : null,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 🏷 Теги
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Tags", style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),

                    TagSelector(
                      allTags: _allTags,
                      selected: _selectedTags,
                      onChanged: (tags) => setState(() => _selectedTags = tags),
                    ),

                    const SizedBox(height: 16),

                    // 🧠 МУД
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text("Mood", style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 8),

                    MoodPicker(
                      mood: _mood,
                      onChanged: (m)=> setState(()=> _mood = m),
                    ),

                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _saving ? null : _save,
                        icon: const Icon(Icons.save_rounded),
                        label: Text(_saving ? t.saving : t.saveEntry),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
