// lib/screens/settings_cyra.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../data/mitsuri_backup.dart';
import '../data/mitsuri_restore.dart';
import '../data/asfin_memory.dart';
import '../services/celestium_chest.dart';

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
    setState(() {});
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- БЕКАП ----------------------------------------
  // ---------------------------------------------------------------------------

  Future<void> _createBackup() async {
    if (_processing) return;

    final passCtrl = TextEditingController();

    final password = await _askPassword(
      title: "Пароль для бекапу",
      hint: "Введи пароль для шифрування",
      controller: passCtrl,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      final file = await MitsuriBackup.createBackup(password);
      _toast("Бекап створено!\n${file.path.split('/').last}");
    } catch (e) {
      _toast("Помилка створення бекапу: $e");
    } finally {
      setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- ІМПОРТ ---------------------------------------
  // ---------------------------------------------------------------------------

  Future<void> _importBackup() async {
    if (_processing) return;

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mitsu'],
    );

    if (picked == null) return;

    final passCtrl = TextEditingController();

    final password = await _askPassword(
      title: "Пароль бекапу",
      hint: "Введи пароль від бекапу",
      controller: passCtrl,
    );

    if (password == null || password.isEmpty) return;

    setState(() => _processing = true);

    try {
      final file = File(picked.files.single.path!);
      await MitsuriRestore.importBackup(file, password);
      _toast("Бекап успішно імпортовано!");
    } catch (e) {
      _toast("Помилка імпорту: $e");
    } finally {
      setState(() => _processing = false);
    }
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- PIN-код --------------------------------------
  // ---------------------------------------------------------------------------

  Future<void> _setPin() async {
    final ctrl = TextEditingController();

    final pin = await _askPassword(
      title: "Встановити PIN",
      hint: "Введи новий PIN",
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
        content: const Text("Доступ до щоденника буде без захисту."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Скасувати"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Видалити"),
          ),
        ],
      ),
    );

    if (ok == true) {
      await CelestiumChest().clearPin();
      _toast("PIN видалено!");
      _loadPin();
    }
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- ВИДАЛЕННЯ ВСІХ -------------------------------
  // ---------------------------------------------------------------------------

  Future<void> _clearAll() async {
    if (_processing) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Очистити всі записи?"),
        content:
        const Text("Це незворотна дія. Усі нотатки буде знищено."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Скасувати")),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Видалити"),
          ),
        ],
      ),
    );

    if (ok != true) return;

    await AsfinMemory.notesBox?.clear();
    _toast("Усі записи видалено.");
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- ДІАЛОГ ВВЕДЕННЯ ПАРОЛЯ -----------------------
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
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Скасувати")),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, controller.text.trim()),
              child: const Text("ОК")),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- ТОСТИ ----------------------------------------
  // ---------------------------------------------------------------------------

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ---------------------------------------------------------------------------
  // ---------------------------- UI -------------------------------------------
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
                const SizedBox(height: 10),

                // --------------------- Бекап ---------------------
                _buildItem(
                  icon: Icons.backup_rounded,
                  color: Colors.pinkAccent,
                  title: "Створити резервну копію",
                  subtitle: "Зашифрований файл .mitsu",
                  onTap: _createBackup,
                ),

                _buildItem(
                  icon: Icons.restore_rounded,
                  color: Colors.purple,
                  title: "Відновити з бекапу",
                  subtitle: "Імпорт файлу .mitsu",
                  onTap: _importBackup,
                ),

                const Divider(height: 32),

                // --------------------- PIN -----------------------
                _buildItem(
                  icon: Icons.lock_rounded,
                  color: Colors.blueAccent,
                  title: "Встановити / змінити PIN",
                  subtitle: "Поточний PIN: ${_currentPin == null ? "немає" : "встановлений"}",
                  onTap: _setPin,
                ),

                if (_currentPin != null)
                  _buildItem(
                    icon: Icons.lock_open_rounded,
                    color: Colors.orange,
                    title: "Видалити PIN",
                    subtitle: "Повернути відкритий доступ",
                    onTap: _removePin,
                  ),

                const Divider(height: 32),

                // --------------------- Очистка -------------------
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

            if (_processing)
              const Center(child: CircularProgressIndicator()),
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
