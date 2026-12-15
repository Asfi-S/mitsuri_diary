// lib/screens/settings_cyra.dart

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../data/mitsuri_backup.dart';
import '../data/mitsuri_restore.dart';
import '../data/asfin_memory.dart';
import '../services/celestium_chest.dart';
import '../services/notification_service.dart';

import 'about_mitsuri.dart';

class SettingsCyra extends StatefulWidget {
  final Function(Locale) onChangeLanguage;

  const SettingsCyra({
    super.key,
    required this.onChangeLanguage,
  });

  @override
  State<SettingsCyra> createState() => _SettingsCyraState();
}

class _SettingsCyraState extends State<SettingsCyra> {
  bool _processing = false;
  bool _hasPin = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final has = await CelestiumChest().hasPin();
    if (mounted) setState(() => _hasPin = has);
  }

  // ---------------------------------------------------------------------------
  // BACKUP CREATE
  // ---------------------------------------------------------------------------

  Future<void> _createBackup() async {
    final t = AppLocalizations.of(context)!;

    final password = await _askPassword(
      title: t.backupPasswordTitle,
      hint: t.enterPassword,
      confirm: true, // помилка в паролі = бекап, який неможливо відкрити
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      final savedPath = await MitsuriBackup.createBackup(
        password,
        dialogTitle: t.saveBackupDialog,
      );

      if (savedPath != null && savedPath.isNotEmpty) {
        // універсальний спосіб дістати імʼя файлу (і для Windows, і для Android)
        final fileName = savedPath.split(RegExp(r'[\\/]+')).last;
        _toast("${t.backupCreated}\n$fileName");
      } else {
        _toast(t.cancel);
      }
    } catch (e) {
      _toast("${t.backupError}: $e");
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // BACKUP RESTORE
  // ---------------------------------------------------------------------------

  Future<void> _importBackup() async {
    final t = AppLocalizations.of(context)!;

    final rawBytes = await MitsuriRestore.pickBackupFile();
    if (rawBytes == null) return;

    final password = await _askPassword(
      title: t.backupPasswordTitle,
      hint: t.enterPassword,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      await MitsuriRestore.importBackupBytes(rawBytes, password);
      _toast(t.backupRestored);
    } on RestoreException catch (e) {
      _toast(e.error == RestoreError.wrongPassword
          ? "${t.importError}: ${t.wrongBackupPassword}"
          : "${t.importError}: ${t.badBackupFile}");
    } catch (e) {
      _toast("${t.importError}: $e");
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // PIN
  // ---------------------------------------------------------------------------

  Future<void> _setPin() async {
    final t = AppLocalizations.of(context)!;

    final pin = await _askPassword(
      title: t.setPinTitle,
      hint: t.enterPin,
      numeric: true,
      confirm: true,
    );

    if (pin == null || pin.isEmpty) return;

    // Екран блокування має цифрову клавіатуру — інший PIN там не ввести
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      _toast(t.pinInvalid);
      return;
    }

    await CelestiumChest().savePin(pin);
    _toast(t.pinSaved);
    _loadPin();
  }

  Future<void> _removePin() async {
    final t = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.removePinQuestion),
        content: Text(t.removePinDescription),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );

    if (ok == true) {
      await CelestiumChest().clearPin();
      _toast(t.pinRemoved);
      _loadPin();
    }
  }

  // ---------------------------------------------------------------------------
  // ABOUT
  // ---------------------------------------------------------------------------

  Future<void> _openAbout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutMitsuri() ),
    );
  }

  // ---------------------------------------------------------------------------
  // CLEAR ALL NOTES
  // ---------------------------------------------------------------------------

  Future<void> _clearAll() async {
    final t = AppLocalizations.of(context)!;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(t.clearAllTitle),
        content: Text(t.clearAllWarning),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(t.delete)),
        ],
      ),
    );

    if (ok == true) {
      await AsfinMemory.notesBox?.clear();
      await rescheduleAll(const []); // скасувати всі нагадування
      _toast(t.allNotesDeleted);
    }
  }

  // ---------------------------------------------------------------------------
  // PASSWORD DIALOG
  // ---------------------------------------------------------------------------

  /// Діалог пароля/PIN. При [confirm] просить ввести двічі й повертає
  /// null (з повідомленням), якщо значення не збігаються.
  Future<String?> _askPassword({
    required String title,
    required String hint,
    bool confirm = false,
    bool numeric = false,
  }) async {
    final t = AppLocalizations.of(context)!;
    final ctrl = TextEditingController();
    final repeatCtrl = TextEditingController();

    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: ctrl,
              obscureText: true,
              autofocus: true,
              keyboardType: numeric ? TextInputType.number : null,
              maxLength: numeric ? 6 : null,
              decoration: InputDecoration(hintText: hint),
            ),
            if (confirm)
              TextField(
                controller: repeatCtrl,
                obscureText: true,
                keyboardType: numeric ? TextInputType.number : null,
                maxLength: numeric ? 6 : null,
                decoration: InputDecoration(hintText: t.repeatPassword),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(t.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              if (confirm && ctrl.text.trim() != repeatCtrl.text.trim()) {
                Navigator.pop(dialogContext, _mismatch);
              } else {
                Navigator.pop(dialogContext, ctrl.text.trim());
              }
            },
            child: Text(t.ok),
          ),
        ],
      ),
    );

    ctrl.dispose();
    repeatCtrl.dispose();

    if (identical(result, _mismatch)) {
      _toast(t.passwordsDontMatch);
      return null;
    }
    return result;
  }

  // sentinel: compared via identical(), so typed text never matches it
  static const _mismatch = '<mismatch>';

  // ---------------------------------------------------------------------------
  // TOAST
  // ---------------------------------------------------------------------------

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.settings),
        centerTitle: true,
      ),
      body: AbsorbPointer(
        absorbing: _processing,
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildItem(
                  icon: Icons.backup_rounded,
                  color: Colors.pinkAccent,
                  title: t.createBackup,
                  subtitle: t.zipOrMitsu,
                  onTap: _createBackup,
                ),
                _buildItem(
                  icon: Icons.restore_rounded,
                  color: Colors.purple,
                  title: t.restoreBackup,
                  subtitle: t.selectBackupFile,
                  onTap: _importBackup,
                ),
                const Divider(),
                _buildItem(
                  icon: Icons.language_rounded,
                  color: Colors.teal,
                  title: t.language,
                  subtitle: t.changeLanguage,
                  onTap: _showLanguageDialog,
                ),
                const Divider(),
                _buildItem(
                  icon: Icons.lock_rounded,
                  color: Colors.blueAccent,
                  title: t.setOrChangePin,
                  subtitle: "${t.current}: ${_hasPin ? t.enabled : t.none}",
                  onTap: _setPin,
                ),
                if (_hasPin)
                  _buildItem(
                    icon: Icons.lock_open_rounded,
                    color: Colors.orange,
                    title: t.removePin,
                    subtitle: t.removeProtection,
                    onTap: _removePin,
                  ),
                const Divider(),
                _buildItem(
                  icon: Icons.info_rounded,
                  color: Colors.blueGrey,
                  title: t.about,
                  subtitle: t.aboutApp,
                  onTap: _openAbout,
                ),
                const Divider(),
                _buildItem(
                  icon: Icons.delete_forever,
                  color: Colors.redAccent,
                  title: t.clearAllNotes,
                  subtitle: t.irreversibleAction,
                  onTap: _clearAll,
                ),
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    "© 2025 Asfinian Studio",
                    style: TextStyle(
                      color: theme.brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.black54,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            if (_processing) const Center(child: CircularProgressIndicator()),
          ],
        ),
      ),
    );
  }

  // LANGUAGE SELECTOR

  // LANGUAGE SELECTOR

  void _showLanguageDialog() {
    final t = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(t.language),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text("English"),
                onTap: () {
                  widget.onChangeLanguage(const Locale('en'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text("Українська"),
                onTap: () {
                  widget.onChangeLanguage(const Locale('uk'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text("日本語"),
                onTap: () {
                  widget.onChangeLanguage(const Locale('ja'));
                  Navigator.pop(context);
                },
              ),
              ListTile(
                title: const Text("中文 (简体，中国)"),
                onTap: () {
                  widget.onChangeLanguage(const Locale('zh','CN'));
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildItem({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title),
      subtitle: Text(subtitle),
      onTap: onTap,
    );
  }
}
