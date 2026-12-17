import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/tag_store.dart';

/// Діалог введення назви тегу. Повертає введений текст або null (скасовано).
Future<String?> showTagNameDialog(
  BuildContext context, {
  required String title,
  String initial = '',
}) async {
  final t = AppLocalizations.of(context)!;
  final ctrl = TextEditingController(text: initial);

  final result = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        maxLength: TagStore.maxLength,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(hintText: t.tagNameHint, prefixText: '#'),
        onSubmitted: (v) => Navigator.pop(dialogContext, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(t.cancel),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(dialogContext, ctrl.text),
          child: Text(t.ok),
        ),
      ],
    ),
  );

  ctrl.dispose();
  return result;
}
