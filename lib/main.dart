// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'l10n/app_localizations.dart';

import 'package:hive_flutter/hive_flutter.dart';

import 'models/diary_entry.dart';
import 'data/asfin_memory.dart';
import 'services/celestium_chest.dart';
import 'services/settings_memory.dart';   // ⭐ ДОДАНО

import 'screens/home_asfin.dart';
import 'screens/lock_gate.dart';

import 'theme/mitsuri_light.dart';
import 'theme/mitsuri_dark.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🟣 1. Ініціалізація Hive
  await Hive.initFlutter();

  // 🟣 2. Реєстрація адаптерів (важливо перед openBox)
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(DiaryEntryAdapter());
  }

  // 🟣 3. Відкриваємо Box
  final diaryBox = await Hive.openBox('diary');

  // 🟣 4. Очистка — тимчасово для міграції (потім можеш видалити)
  await diaryBox.clear();

  // ⭐ 5. INIT SharedPreferences
  await SettingsMemory.init();

  // 🔐 6. AES KEY
  final chest = CelestiumChest();
  final aesKey = await chest.getOrCreateCipherKey();

  // 📦 7. LOCAL DB  (AsfinMemory тепер має відкритий box!)
  await AsfinMemory.initWithKey(aesKey);

  // 🚀 8. RUN APP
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

  @override
  void initState() {
    super.initState();

    // ⭐ Завантажуємо збережену тему
    _crystalTheme = SettingsMemory.loadTheme();

    // ⭐ Завантажуємо збережену мову
    _currentLocale = SettingsMemory.loadLocale();
  }

  // ⭐ Перемикач теми з автозбереженням
  void _switchTheme() {
    setState(() {
      _crystalTheme =
      _crystalTheme == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });

    SettingsMemory.saveTheme(_crystalTheme);
  }

  // ⭐ Перемикач мови з автозбереженням
  void _changeLanguage(Locale locale) {
    setState(() {
      _currentLocale = locale;
    });

    SettingsMemory.saveLocale(locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mitsuri Diary",
      debugShowCheckedModeBanner: false,

      // 🌍 LOCALIZATION
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('en'),
        Locale('uk'),
        Locale('ja'),
        Locale('zh','CN'),
      ],

      locale: _currentLocale,

      // 🎨 THEMES
      theme: mitsuriLight,
      darkTheme: mitsuriDark,
      themeMode: _crystalTheme,

      // 🔐 PIN → HOME
      home: LockGate(
        child: HomeAsfin(
          onToggleTheme: _switchTheme,
          onChangeLanguage: _changeLanguage,
        ),
      ),
    );
  }
}
