import 'package:flutter/material.dart';

// локалізації
import '../l10n/app_localizations.dart';

import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';
import '../utils/date_format.dart';

// 🆕 додаємо
import '../widgets/tag_selector.dart';
import '../widgets/mood_picker.dart';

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

  // 🏷 Tags
  List<String> _selectedTags = [];

  // 😃 Mood 0-5
  int _mood = 3;

  // 📌 Pinned
  bool _isPinned = false;

  // дефолтні теги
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

      _selectedTags = List<String>.from(widget.existing!.tags);
      _mood = widget.existing!.mood;
      _isPinned = widget.existing!.isPinned; // 🆕
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  Future<bool> _confirmExit() async {
    if (_textCtrl.text.trim().isEmpty && _titleCtrl.text.trim().isEmpty) return true;

    return await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Discard changes?"),
        content: const Text("You have unsaved text."),
        actions: [
          TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text("Cancel")),
          ElevatedButton(onPressed: ()=>Navigator.pop(context,true), child: const Text("Exit")),
        ],
      ),
    ) ?? false;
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
          isPinned: _isPinned,
        );
      } else {
        entry = widget.existing!.copyWith(
          chronicleText: combined,
          tunedAt: now,
          tags: _selectedTags,
          mood: _mood,
          isPinned: _isPinned,
        );
      }

      await AsfinMemory.save(entry);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Saved ✓")),
      );

      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _insertDate() {
    final timestamp = AsfinDate.format(DateTime.now());
    final pos = _textCtrl.selection.baseOffset;
    final newText = _textCtrl.text.replaceRange(pos, pos, "\n[$timestamp] ");
    setState(() => _textCtrl.text = newText);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final isEditing = widget.existing != null;

    return WillPopScope(
      onWillPop: _confirmExit,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isEditing ? t.editEntry : t.newEntry),
          actions: [
            IconButton(
              icon: Icon(_isPinned ? Icons.push_pin : Icons.push_pin_outlined, color: Colors.amber),
              onPressed: ()=>setState(()=>_isPinned = !_isPinned),
            ),
            IconButton(
              icon: const Icon(Icons.event),
              onPressed: _insertDate,
            ),
            IconButton(
              icon: const Icon(Icons.save_alt_rounded),
              onPressed: _save,
            ),
          ],
        ),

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
                        validator: (v) => v!.trim().isEmpty ? t.titleRequired : null,
                      ),

                      const SizedBox(height: 12),

                      Expanded(
                          child: TextFormField(
                            controller: _textCtrl,
                            maxLines: null,
                            expands: true,
                            decoration: InputDecoration(
                              labelText: t.createContentHint,
                              alignLabelWithHint: true,
                            ),
                            validator: (v) => v!.trim().isEmpty ? t.contentRequired : null,
                          )),

                      const SizedBox(height: 14),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Tags", style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      TagSelector(allTags: _allTags, selected: _selectedTags,
                        onChanged: (v)=> setState(()=>_selectedTags = v),
                      ),

                      const SizedBox(height: 16),

                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Mood", style: TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(height: 8),
                      MoodPicker(mood:_mood, onChanged:(m)=>setState(()=>_mood=m)),

                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          child: Text(_saving ? "Saving..." : t.saveEntry),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
