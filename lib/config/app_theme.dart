import 'package:flutter/material.dart';


class AppColors {
  // Brand
  static const Color cream     = Color(0xFFFFF9F2);
  static const Color vanilla   = Color(0xFFF7EDD8);
  static const Color caramel   = Color(0xFFC8843A);
  static const Color caramel2  = Color(0xFFE8943A);
  static const Color chocolate = Color(0xFF2E1A0E);
  static const Color chocMid   = Color(0xFF5C3A1E);
  // Accents
  static const Color strawberry = Color(0xFFE8526A);
  static const Color mint       = Color(0xFF4ECBA0);
  static const Color blueberry  = Color(0xFF6B5CE7);
  static const Color sky        = Color(0xFF3B9EF5);
  static const Color amber      = Color(0xFFF5A623);
  // UI
  static const Color muted  = Color(0xFF9B7B68);
  static const Color border = Color(0xFFEAD8C4);
  static const Color sidebarBg = Color(0xFF1E0F08);
  static const Color danger  = Color(0xFFE8526A);
  static const Color success = Color(0xFF4ECBA0);
  static const Color warning = Color(0xFFF5A623);
  // Subscription tiers
  static const Color planFree    = Color(0xFF9B7B68);
  static const Color planBasic   = Color(0xFF3B9EF5);
  static const Color planPro     = Color(0xFFC8843A);
  static const Color planEnterprise = Color(0xFF6B5CE7);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
  seedColor: AppColors.caramel,
  primary: AppColors.caramel,
  secondary: AppColors.strawberry,
  surface: AppColors.cream,
  onPrimary: Colors.white,
  onSurface: AppColors.chocolate,
),
      scaffoldBackgroundColor: AppColors.cream,
      
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.caramel,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cream,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.caramel, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
      cardTheme: CardThemeData(
       color: Colors.white,
       elevation: 0,
       shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
     ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.chocolate),
        titleTextStyle: TextStyle(
          color: AppColors.chocolate, fontSize: 18, fontWeight: FontWeight.w700,
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.sidebarBg,
        selectedItemColor: AppColors.caramel,
        unselectedItemColor: Colors.white38,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData.dark(useMaterial3: true).copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.caramel,
        brightness: Brightness.dark,
        primary: AppColors.caramel,
      ),
      scaffoldBackgroundColor: const Color(0xFF0C1017),
    );
  }
}

