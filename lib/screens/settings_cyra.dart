// lib/screens/settings_cyra.dart

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

import '../data/mitsuri_backup.dart';
import '../data/mitsuri_restore.dart';
import '../data/asfin_memory.dart';
import '../services/celestium_chest.dart';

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
  String? _currentPin;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    _currentPin = await CelestiumChest().loadPin();
    if (mounted) setState(() {});
  }

  // ---------------------------------------------------------------------------
  // BACKUP CREATE
  // ---------------------------------------------------------------------------

  Future<void> _createBackup() async {
    final t = AppLocalizations.of(context)!;

    final ctrl = TextEditingController();
    final password = await _askPassword(
      title: t.backupPasswordTitle,
      hint: t.enterPassword,
      controller: ctrl,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      final savedPath = await MitsuriBackup.createBackup(password);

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
      setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // BACKUP RESTORE
  // ---------------------------------------------------------------------------

  Future<void> _importBackup() async {
    final t = AppLocalizations.of(context)!;

    final rawBytes = await MitsuriRestore.pickBackupFile();
    if (rawBytes == null) return;

    final ctrl = TextEditingController();
    final password = await _askPassword(
      title: t.backupPasswordTitle,
      hint: t.enterPassword,
      controller: ctrl,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      await MitsuriRestore.importBackupBytes(rawBytes, password);
      _toast(t.backupRestored);
    } catch (e) {
      _toast("${t.importError}: $e");
    } finally {
      setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // PIN
  // ---------------------------------------------------------------------------

  Future<void> _setPin() async {
    final t = AppLocalizations.of(context)!;

    final ctrl = TextEditingController();
    final pin = await _askPassword(
      title: t.setPinTitle,
      hint: t.enterPin,
      controller: ctrl,
    );

    if (pin == null || pin.isEmpty) return;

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
      _toast(t.allNotesDeleted);
    }
  }

  // ---------------------------------------------------------------------------
  // PASSWORD DIALOG
  // ---------------------------------------------------------------------------

  Future<String?> _askPassword({
    required String title,
    required String hint,
    required TextEditingController controller,
  }) {
    final t = AppLocalizations.of(context)!;

    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(t.ok),
          ),
        ],
      ),
    );
  }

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
                  subtitle: "${t.current}: ${_currentPin == null ? t.none : t.enabled}",
                  onTap: _setPin,
                ),
                if (_currentPin != null)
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
