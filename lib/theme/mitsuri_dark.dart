// lib/theme/mitsuri_dark.dart

import 'package:flutter/material.dart';

final ThemeData mitsuriDark = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorSchemeSeed: const Color(0xFFBA68C8),
  scaffoldBackgroundColor: const Color(0xFF1A1124),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF6A1B9A),
    foregroundColor: Colors.white,
  ),
);
