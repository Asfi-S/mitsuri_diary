// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'l10n/app_localizations.dart';

import 'data/asfin_memory.dart';
import 'services/celestium_chest.dart';
import 'services/notification_service.dart';
import 'services/settings_memory.dart';
import 'services/tag_store.dart';
import 'services/trash_service.dart';
import 'data/draft_store.dart';

import 'screens/home_asfin.dart';
import 'screens/lock_gate.dart';

import 'theme/mitsuri_light.dart';
import 'theme/mitsuri_dark.dart';

const _localizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const _supportedLocales = [
  Locale('en'), Locale('uk'), Locale('ja'), Locale('zh', 'CN'),
];

// ----------------------------------------------------
// INIT CORE — незалежні кроки виконуються паралельно
// ----------------------------------------------------
Future<void> initCore() async {
  await Future.wait([
    // 🔔 Часовий пояс + сповіщення (помилка тут не повинна блокувати щоденник)
    initNotifications().catchError((Object e) {
      debugPrint("⚠ Notifications init failed: $e");
    }),

    // ⚙ SharedPreferences
    SettingsMemory.init(),

    // 🏷 Список тегів (захищене сховище)
    TagStore.init(),

    // 📦 Hive + 🔐 AES-ключ → 💾 зашифрована база
    () async {
      final results = await Future.wait([
        Hive.initFlutter(),
        CelestiumChest().getOrCreateCipherKey(),
      ]);
      final cipher = results[1] as ({List<int> key, bool created});
      await AsfinMemory.initWithKey(cipher.key, keyIsNew: cipher.created);
      await TrashService.purgeExpired().catchError((Object e) {
        debugPrint("⚠ Trash purge failed: $e");
        return 0;
      });
      await DraftStore.init(cipher.key, keyIsNew: cipher.created);
    }(),
  ]);
}

// ----------------------------------------------------
// MAIN
// ----------------------------------------------------
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const LoadingApp()); // splash поки все грузиться
  try {
    await initCore();
  } catch (e, st) {
    debugPrint("❌ Core init failed: $e\n$st");
    runApp(StartupErrorApp(error: e));
    return;
  }
  runApp(const MitsuriDiary());
}

// ----------------------------------------------------
// Loading splash
// ----------------------------------------------------
class LoadingApp extends StatelessWidget {
  const LoadingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.pink.shade100,
        body: const Center(
          child: CircularProgressIndicator(color: Colors.pink),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// Помилка старту (наприклад, недоступне захищене сховище)
// ----------------------------------------------------
class StartupErrorApp extends StatelessWidget {
  final Object error;
  const StartupErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: _localizationsDelegates,
      supportedLocales: _supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: Colors.pink.shade100,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.pink),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context)!.startupError,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text("$error", textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// APP UI
// ----------------------------------------------------
class MitsuriDiary extends StatefulWidget {
  const MitsuriDiary({super.key});
  @override
  State<MitsuriDiary> createState() => _MitsuriDiaryState();
}

class _MitsuriDiaryState extends State<MitsuriDiary> {
  ThemeMode _theme = ThemeMode.light;
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _theme = SettingsMemory.loadTheme();
    _locale = SettingsMemory.loadLocale();
  }

  void switchTheme() {
    setState(() => _theme = _theme == ThemeMode.light ? ThemeMode.dark : ThemeMode.light);
    SettingsMemory.saveTheme(_theme);
  }

  void changeLang(Locale l) {
    setState(() => _locale = l);
    SettingsMemory.saveLocale(l);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mitsuri Diary",
      debugShowCheckedModeBanner: false,
      localizationsDelegates: _localizationsDelegates,
      supportedLocales: _supportedLocales,
      locale: _locale,
      theme: mitsuriLight,
      darkTheme: mitsuriDark,
      themeMode: _theme,
      // 🔒 Замок поверх усього навігатора — блокує й відкритий редактор
      builder: (context, child) => LockGate(child: child!),
      home: HomeAsfin(
        onToggleTheme: switchTheme,
        onChangeLanguage: changeLang,
      ),
    );
  }
}
