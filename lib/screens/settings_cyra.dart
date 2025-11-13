// lib/screens/settings_cyra.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../data/mitsuri_backup.dart';
import '../data/mitsuri_restore.dart';
import '../data/asfin_memory.dart';
import '../services/celestium_chest.dart';
import 'about_mitsuri.dart';

class SettingsCyra extends StatefulWidget {
  const SettingsCyra({super.key});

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
  // БЕКАП ZIP (оновлений)
  // ---------------------------------------------------------------------------

  Future<void> _createBackup() async {
    if (_processing) return;

    final ctrl = TextEditingController();
    final password = await _askPassword(
      title: "Пароль для бекапу",
      hint: "Введи пароль",
      controller: ctrl,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      final file = await MitsuriBackup.createBackup(password);
      _toast("Бекап створено!\n${file.path.split('/').last}");
    } catch (e) {
      _toast("Помилка бекапу: $e");
    } finally {
      setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // ІМПОРТ ZIP / .mitsu (оновлений)
  // ---------------------------------------------------------------------------

  Future<void> _importBackup() async {
    if (_processing) return;

    final picked = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.any,
    );

    if (picked == null) return;

    final path = picked.files.single.path!;
    if (!path.toLowerCase().endsWith(".mitsu") &&
        !path.toLowerCase().endsWith(".zip")) {
      _toast("Файл має бути .mitsu або .zip");
      return;
    }

    final ctrl = TextEditingController();
    final password = await _askPassword(
      title: "Пароль бекапу",
      hint: "Введи пароль",
      controller: ctrl,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      await MitsuriRestore.importBackup(File(path), password);
      _toast("Бекап імпортовано!");
    } catch (e) {
      _toast("Помилка імпорту: $e");
    } finally {
      setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // PIN
  // ---------------------------------------------------------------------------

  Future<void> _setPin() async {
    final ctrl = TextEditingController();
    final pin = await _askPassword(
      title: "Встановити PIN",
      hint: "Введи PIN",
      controller: ctrl,
    );

    if (pin == null || pin.isEmpty) return;

    await CelestiumChest().savePin(pin);
    _toast("PIN збережено!");
    _loadPin();
  }

  Future<void> _removePin() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Видалити PIN?"),
        content: const Text("Захист застосунку буде вимкнено."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Скасувати")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Видалити")),
        ],
      ),
    );

    if (ok == true) {
      await CelestiumChest().clearPin();
      _toast("PIN видалено.");
      _loadPin();
    }
  }

  // ---------------------------------------------------------------------------
  // ПРО ЗАСТОСУНОК
  // ---------------------------------------------------------------------------

  Future<void> _openAbout() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AboutMitsuri()),
    );
  }

  // ---------------------------------------------------------------------------
  // ВИДАЛИТИ ВСЕ
  // ---------------------------------------------------------------------------

  Future<void> _clearAll() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Очистити всі записи?"),
        content: const Text("Це незворотна дія."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Скасувати")),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text("Видалити")),
        ],
      ),
    );

    if (ok == true) {
      await AsfinMemory.notesBox?.clear();
      _toast("Усі записи видалено.");
    }
  }

  // ---------------------------------------------------------------------------
  // Діалог пароля
  // ---------------------------------------------------------------------------

  Future<String?> _askPassword({
    required String title,
    required String hint,
    required TextEditingController controller,
  }) {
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
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Скасувати")),
          ElevatedButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text("ОК")),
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
    final scheme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Налаштування"),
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
                  title: "Створити резервну копію",
                  subtitle: "ZIP або .mitsu",
                  onTap: _createBackup,
                ),

                _buildItem(
                  icon: Icons.restore_rounded,
                  color: Colors.purple,
                  title: "Відновити з бекапу",
                  subtitle: "Обрати файл .zip або .mitsu",
                  onTap: _importBackup,
                ),

                const Divider(height: 30),

                _buildItem(
                  icon: Icons.lock_rounded,
                  color: Colors.blueAccent,
                  title: "Встановити / змінити PIN",
                  subtitle: "Поточний: ${_currentPin == null ? "немає" : "встановлено"}",
                  onTap: _setPin,
                ),

                if (_currentPin != null)
                  _buildItem(
                    icon: Icons.lock_open_rounded,
                    color: Colors.orange,
                    title: "Видалити PIN",
                    subtitle: "Зняти захист",
                    onTap: _removePin,
                  ),

                const Divider(height: 30),

                _buildItem(
                  icon: Icons.info_rounded,
                  color: Colors.blueGrey,
                  title: "Про застосунок",
                  subtitle: "Інформація про Mitsuri Diary",
                  onTap: _openAbout,
                ),

                const Divider(height: 30),

                _buildItem(
                  icon: Icons.delete_forever,
                  color: Colors.redAccent,
                  title: "Очистити всі нотатки",
                  subtitle: "Незворотна дія",
                  onTap: _clearAll,
                ),

                const SizedBox(height: 20),

                Center(
                  child: Text(
                    "© 2025 Asfinian Studio",
                    style: TextStyle(
                      color: scheme.brightness == Brightness.dark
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
