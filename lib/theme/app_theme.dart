import 'package:flutter/material.dart';

class AppColors {
  // Latar & Gradasi Lavender Modern
  static const Color bgTop = Color(0xFFDDD0F0);
  static const Color bgBase = Color(0xFFD2C2E8);
  static const Color bgBottom = Color(0xFFC4B0E0);

  static const Color splashTop = Color(0xFFD8C7EE);
  static const Color splashMid = Color(0xFFA265E6);
  static const Color splashBottom = Color(0xFF7C3AED);

  // Kartu & Permukaan Glass
  static const Color cardSurface = Color(0xFFF3EFF9);
  static const Color cardInput = Color(0xFFECE6F5);
  static const Color primaryPurple = Color(0xFF8B46E8);
  static const Color deepPurple = Color(0xFF4C1D95);

  // Teks
  static const Color textDark = Color(0xFF1E1533);
  static const Color textMuted = Color(0xFF5D5275);

  // Indikator Sentimen
  static const Color negativeRed = Color(0xFFE11D48);
  static const Color negativePillBg = Color(0xFFFCE7F3);
  static const Color positiveGreen = Color(0xFF0D9488);
  static const Color positivePillBg = Color(0xFFCCFBF1);
  static const Color neutralSlate = Color(0xFF475569);
  static const Color neutralPillBg = Color(0xFFE2E8F0);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bgBase,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryPurple,
        primary: AppColors.primaryPurple,
        surface: AppColors.cardSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: AppColors.textDark,
        titleTextStyle: TextStyle(
          color: AppColors.textDark,
          fontSize: 17,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  static BoxDecoration get mainBackgroundGradient => const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.bgTop, AppColors.bgBase, AppColors.bgBottom],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      );

  static BoxDecoration glassCard({double radius = 20, Color? color}) {
    return BoxDecoration(
      color: (color ?? AppColors.cardSurface).withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.65),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: AppColors.deepPurple.withValues(alpha: 0.07),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }
}