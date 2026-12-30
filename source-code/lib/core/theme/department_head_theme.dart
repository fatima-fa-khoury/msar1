import 'package:flutter/material.dart';

abstract final class DepartmentHeadColors {
  static const forestDeep = Color(0xFF002623);
  static const forest = Color(0xFF054239);
  static const forestSoft = Color(0xFF428177);
  static const forestTint = Color(0xFFDDEBE7);
  static const wheat = Color(0xFFB9A779);
  static const wheatPale = Color(0xFFEDEBE0);
  static const canvas = Color(0xFFF8F7F2);
  static const border = Color(0xFFDCD8C9);
  static const muted = Color(0xFF3D3A3B);
  static const umber = Color(0xFF6B1F2A);
  static const umberTint = Color(0xFFF7EAEC);
}

abstract final class DepartmentHeadTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: 'NotoSansArabic',
    scaffoldBackgroundColor: DepartmentHeadColors.canvas,
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DepartmentHeadColors.canvas,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    // Diab's outlined form fields are styled per-widget there.
    // Reuse those field values; button defaults stay identical to its theme.
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: DepartmentHeadColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: DepartmentHeadColors.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    ),
    colorScheme: ColorScheme.fromSeed(
      seedColor: DepartmentHeadColors.forest,
      primary: DepartmentHeadColors.forest,
      onPrimary: Colors.white,
      secondary: DepartmentHeadColors.forestSoft,
      onSecondary: Colors.white,
      tertiary: DepartmentHeadColors.wheat,
      onTertiary: DepartmentHeadColors.forestDeep,
      surface: Colors.white,
      onSurface: DepartmentHeadColors.forestDeep,
      error: DepartmentHeadColors.umber,
      onError: Colors.white,
      errorContainer: DepartmentHeadColors.umberTint,
      onErrorContainer: DepartmentHeadColors.umber,
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: DepartmentHeadColors.forestDeep,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(
        color: DepartmentHeadColors.forestDeep,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        color: DepartmentHeadColors.forestDeep,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: DepartmentHeadColors.forestDeep),
      bodyMedium: TextStyle(color: DepartmentHeadColors.forestDeep),
    ),
  );
}
