import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../data/asfin_memory.dart';
import '../l10n/app_localizations.dart';
import '../models/diary_entry.dart';
import '../services/trash_service.dart';

/// «Нещодавно видалені»: записи лежать тут 30 днів, їх можна повернути.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  Future<bool> _confirm(BuildContext context, String title, String body) async {
    final t = AppLocalizations.of(context)!;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(title),
            content: Text(body),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(t.cancel),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(t.delete),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;

    return ValueListenableBuilder<Box<DiaryEntry>>(
      valueListenable: AsfinMemory.notesBox!.listenable(),
      builder: (context, box, _) {
        final trash = AsfinMemory.getTrash();
        final now = DateTime.now();

        return Scaffold(
          appBar: AppBar(
            title: Text(t.trash),
            actions: [
              if (trash.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded),
                  tooltip: t.emptyTrash,
                  onPressed: () async {
                    final ok = await _confirm(
                      context,
                      t.emptyTrash,
                      t.emptyTrashQuestion(trash.length),
                    );
                    if (ok) await TrashService.empty();
                  },
                ),
            ],
          ),
          body: trash.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(t.trashEmpty, textAlign: TextAlign.center),
                  ),
                )
              : ListView.separated(
                  itemCount: trash.length + 1,
                  separatorBuilder: (_, i) =>
                      i == 0 ? const SizedBox.shrink() : const Divider(height: 1),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                        child: Text(t.trashHint,
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      );
                    }
                    final e = trash[i - 1];
                    return ListTile(
                      leading: Text(moodEmoji(e.mood), style: const TextStyle(fontSize: 22)),
                      title: Text(e.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(
                        "${e.bornAtFormatted(context)}\n${t.trashDaysLeft(trashDaysLeft(e, now))}",
                      ),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.restore_rounded, color: Colors.green),
                            tooltip: t.restoreEntry,
                            onPressed: () async {
                              await TrashService.restore(e);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(t.entryRestored)),
                                );
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent),
                            tooltip: t.deleteForever,
                            onPressed: () async {
                              final ok = await _confirm(
                                context,
                                t.deleteForever,
                                t.deleteForeverQuestion,
                              );
                              if (ok) await TrashService.deleteForever(e);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
