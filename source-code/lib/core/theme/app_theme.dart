import 'package:flutter/material.dart';

abstract final class AppColors {
  static const navy = Color(0xFF061B3D);
  static const teal = Color(0xFF00786D);
  static const mint = Color(0xFF96F0E6);
  static const canvas = Color(0xFFF6F8FD);
  static const paleBlue = Color(0xFFEDF2FE);
  static const border = Color(0xFFE9EDF5);
  static const muted = Color(0xFF697386);
}

abstract final class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.navy,
      surface: Colors.white,
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        color: AppColors.navy,
        fontWeight: FontWeight.w800,
      ),
      titleLarge: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(
        color: AppColors.navy,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: TextStyle(color: AppColors.navy),
      bodyMedium: TextStyle(color: AppColors.navy),
    ),
  );
}
