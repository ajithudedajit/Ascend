import 'package:flutter/material.dart';

/// Material 3 theming with light and dark support.
class AppTheme {
  const AppTheme._();

  static const _seed = Color(0xFF4F46E5);

  static ThemeData light() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      );

  static ThemeData dark() => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      );
}
