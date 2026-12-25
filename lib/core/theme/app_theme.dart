import 'package:flutter/material.dart';

abstract final class AppColors {
  static const indigo = Color(0xFF3B33C7);
  static const navy = Color(0xFF2B2A8C);
  static const peach = Color(0xFFFDE9DC);
  static const orange = Color(0xFFFF6B3D);
  static const yellow = Color(0xFFFFB81C);
  static const textDark = Color(0xFF1C1C28);
  static const textGrey = Color(0xFF8E8E9A);
  static const line = Color(0xFFE6E0EA);
  static const star = Color(0xFFFFB81C);

  static const tiles = [
    Color(0xFFD9F0FF),
    Color(0xFFFFE3D6),
    Color(0xFFFFF0C9),
    Color(0xFFE0F6F2),
    Color(0xFFECE6FF),
  ];

  static Color tile(int id) => tiles[id % tiles.length];
}

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.indigo,
      primary: AppColors.indigo,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.textDark,
      elevation: 0,
    ),
    inputDecorationTheme: const InputDecorationTheme(
      labelStyle: TextStyle(color: AppColors.textGrey, fontSize: 13),
      enabledBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.line),
      ),
      focusedBorder: UnderlineInputBorder(
        borderSide: BorderSide(color: AppColors.indigo, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.indigo,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
  );
}
