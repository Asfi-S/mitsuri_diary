// lib/screens/entry_lumin.dart

import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';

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

  @override
  void initState() {
    super.initState();

    if (widget.existing != null) {
      _titleCtrl.text = widget.existing!.chronicleText.split('\n').first;
      _textCtrl.text = widget.existing!.chronicleText;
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

      final text = _textCtrl.text.trim();

      DiaryEntry entry;

      if (widget.existing == null) {
        /// Створення нового запису
        entry = DiaryEntry(
          luminId: now.millisecondsSinceEpoch.toString(),
          chronicleText: text,
          bornAt: now,
          tunedAt: now,
        );
      } else {
        /// Оновлення існуючого
        entry = widget.existing!.copyWith(
          chronicleText: text,
          tunedAt: now,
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
    final isEditing = widget.existing != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редагувати запис' : 'Новий запис'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Заголовок'),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Вкажи заголовок' : null,
              ),

              const SizedBox(height: 12),

              Expanded(
                child: TextFormField(
                  controller: _textCtrl,
                  decoration: const InputDecoration(labelText: 'Текст'),
                  maxLines: null,
                  expands: true,
                  validator: (v) =>
                  (v == null || v.trim().isEmpty)
                      ? 'Напиши щось у записі'
                      : null,
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Збереження…' : 'Зберегти'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
