import 'package:flutter/material.dart';

class AppColors {
  // Latar Belakang Putih Bersih & Aksen Biru Pilihan
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color softWhite = Color(0xFFF8FAFC);
  static const Color skyCyan = Color(0xFF83D7EA);
  static const Color steelBlue = Color(0xFF4688BD);
  static const Color deepNavy = Color(0xFF304B8E);

  // Teks & Track
  static const Color textDark = Color(0xFF1A2744);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFE2E8F0);
  static const Color trackMuted = Color(0xFFE8EEF5);

  // Warna Semantik Sentimen
  static const Color positiveTeal = Color(0xFF1E8E7E);
  static const Color negativeCoral = Color(0xFFC44D58);
  static const Color neutralSlate = Color(0xFF5A6B82);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.pureWhite,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.deepNavy,
        surface: AppColors.pureWhite,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textDark,
        titleTextStyle: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: AppColors.textDark,
          letterSpacing: -0.2,
        ),
      ),
    );
  }
}