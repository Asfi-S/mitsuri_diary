import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/asfin_memory.dart';
import '../l10n/app_localizations.dart';
import '../models/diary_entry.dart';
import '../services/tag_store.dart';
import '../widgets/tag_name_dialog.dart';

/// Керування тегами: додати, перейменувати (у всіх записах), видалити.
class TagsScreen extends StatelessWidget {
  const TagsScreen({super.key});

  Future<void> _add(BuildContext context) async {
    final t = AppLocalizations.of(context)!;
    final name = await showTagNameDialog(context, title: t.newTag);
    if (name != null) await TagStore.add(name);
  }

  Future<void> _rename(BuildContext context, String tag) async {
    final t = AppLocalizations.of(context)!;
    final name = await showTagNameDialog(context, title: t.renameTag, initial: tag);
    if (name == null) return;

    final normalized = normalizeTag(name);
    if (normalized == null || normalized == tag) return;

    // Перейменування в тег, що вже існує, = злиття двох тегів
    final clash = findTag(TagStore.available(AsfinMemory.getAll()), normalized);
    if (clash != null && clash != tag && context.mounted) {
      final ok = await _confirm(context, t.mergeTagsQuestion(tag, clash), t.ok);
      if (ok != true) return;
      await TagStore.rename(tag, clash);
      return;
    }
    await TagStore.rename(tag, normalized);
  }

  Future<void> _delete(BuildContext context, String tag, int count) async {
    final t = AppLocalizations.of(context)!;
    final ok = await _confirm(context, t.deleteTagQuestion(tag, count), t.delete);
    if (ok == true) await TagStore.delete(tag);
  }

  Future<bool?> _confirm(BuildContext context, String text, String action) {
    final t = AppLocalizations.of(context)!;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(t.manageTags)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _add(context),
        tooltip: t.newTag,
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder<List<String>>(
        valueListenable: TagStore.tags,
        builder: (context, _, __) => ValueListenableBuilder<Box<DiaryEntry>>(
          valueListenable: AsfinMemory.notesBox!.listenable(),
          builder: (context, box, _) {
            final entries = AsfinMemory.live(box.values).toList();
            final tags = TagStore.available(entries);
            final counts = <String, int>{};
            for (final e in entries) {
              for (final tag in e.tags) {
                counts[tag] = (counts[tag] ?? 0) + 1;
              }
            }

            if (tags.isEmpty) {
              return Center(child: Text(t.noTags));
            }

            return ListView.separated(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: tags.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final tag = tags[i];
                final count = counts[tag] ?? 0;
                return ListTile(
                  leading: const Icon(Icons.tag, color: Colors.pinkAccent),
                  title: Text(tag),
                  subtitle: Text(t.entriesCount(count)),
                  onTap: () => _rename(context, tag),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        tooltip: t.renameTag,
                        onPressed: () => _rename(context, tag),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: t.delete,
                        onPressed: () => _delete(context, tag, count),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
