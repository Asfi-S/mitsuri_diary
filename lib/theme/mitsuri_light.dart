// lib/theme/mitsuri_light.dart

import 'package:flutter/material.dart';

final ThemeData mitsuriLight = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  colorSchemeSeed: const Color(0xFFF48FB1),
  scaffoldBackgroundColor: const Color(0xFFFFF0F7),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFF8BBD0),
    foregroundColor: Colors.white,
    elevation: 2,
  ),
);
