// lib/screens/create_new.dart
import 'package:flutter/material.dart';
import '../models/diary_entry.dart';
import '../data/asfin_memory.dart';

class CreateNew extends StatefulWidget {
  const CreateNew({super.key});

  @override
  State<CreateNew> createState() => _CreateNewState();
}

class _CreateNewState extends State<CreateNew> {
  final _textCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_textCtrl.text.trim().isEmpty) return;

    setState(() => _saving = true);

    final now = DateTime.now();
    final entry = DiaryEntry(
      luminId: now.millisecondsSinceEpoch.toString(),
      chronicleText: _textCtrl.text.trim(),
      bornAt: now,
      tunedAt: now,
    );

    await AsfinMemory.save(entry);

    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Новий запис")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                maxLines: null,
                expands: true,
                decoration: const InputDecoration(
                  hintText: "Пиши свої думки тут...",
                ),
              ),
            ),
            const SizedBox(height: 16),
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
