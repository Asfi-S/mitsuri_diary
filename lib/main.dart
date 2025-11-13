// lib/main.dart
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/diary_entry.dart';
import 'data/asfin_memory.dart';
import 'services/celestium_chest.dart';

import 'screens/home_asfin.dart';
import 'screens/lock_gate.dart';

import 'theme/mitsuri_light.dart';
import 'theme/mitsuri_dark.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🟣 1. Запуск Hive
  await Hive.initFlutter();

  // 🟡 2. Реєстрація адаптера DiaryEntry
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(DiaryEntryAdapter());
  }

  // 🔐 3. Отримуємо AES-ключ для шифрування локальної бази
  final chest = CelestiumChest();
  final aesKey = await chest.getOrCreateCipherKey();

  // 📦 4. Відкриваємо зашифровану коробку Hive
  await AsfinMemory.initWithKey(aesKey);

  // 🚀 5. Запуск застосунку
  runApp(const MitsuriDiary());
}

class MitsuriDiary extends StatefulWidget {
  const MitsuriDiary({super.key});

  @override
  State<MitsuriDiary> createState() => _MitsuriDiaryState();
}

class _MitsuriDiaryState extends State<MitsuriDiary> {
  ThemeMode _crystalTheme = ThemeMode.light;

  void _switchTheme() {
    setState(() {
      _crystalTheme =
      _crystalTheme == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mitsuri Diary",
      debugShowCheckedModeBanner: false,

      // 🎨 Теми інтерфейсу
      theme: mitsuriLight,
      darkTheme: mitsuriDark,
      themeMode: _crystalTheme,

      // 🔐 Увімкни PIN-захист тут:
      home: LockGate(
        child: HomeAsfin(onToggleTheme: _switchTheme),
      ),

      // ❗ Якщо хочеш без PIN:
      // home: HomeAsfin(onToggleTheme: _switchTheme),
    );
  }
}
