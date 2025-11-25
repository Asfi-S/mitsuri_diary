// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// ✅ ПРАВИЛЬНИЙ ІМПОРТ ЛОКАЛІЗАЦІЙ (flutter_intl)
import 'l10n/app_localizations.dart';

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

  // 🟣 1. Hive
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(DiaryEntryAdapter());
  }

  // 🔐 2. AES-ключ
  final chest = CelestiumChest();
  final aesKey = await chest.getOrCreateCipherKey();

  // 📦 3. Шифрована локальна база
  await AsfinMemory.initWithKey(aesKey);

  // 🚀 4. Запуск застосунку
  runApp(const MitsuriDiary());
}

class MitsuriDiary extends StatefulWidget {
  const MitsuriDiary({super.key});

  @override
  State<MitsuriDiary> createState() => _MitsuriDiaryState();
}

class _MitsuriDiaryState extends State<MitsuriDiary> {
  ThemeMode _crystalTheme = ThemeMode.light;
  Locale? _currentLocale;

  void _switchTheme() {
    setState(() {
      _crystalTheme =
      _crystalTheme == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  void _changeLanguage(Locale locale) {
    setState(() {
      _currentLocale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mitsuri Diary",
      debugShowCheckedModeBanner: false,

      // 🌍 Локалізація
      localizationsDelegates: const [
        AppLocalizations.delegate,                      // ✔ твоя локалізація
        GlobalMaterialLocalizations.delegate,           // ✔ від Flutter
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('en'),
        Locale('uk'),
      ],

      locale: _currentLocale,   // ✔ активна мова

      // 🎨 Теми
      theme: mitsuriLight,
      darkTheme: mitsuriDark,
      themeMode: _crystalTheme,

      // 🔐 PIN → Home
      home: LockGate(
        child: HomeAsfin(
          onToggleTheme: _switchTheme,
          onChangeLanguage: _changeLanguage,
        ),
      ),
    );
  }
}
