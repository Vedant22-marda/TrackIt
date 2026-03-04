import 'package:flutter/material.dart';

class AppTheme {
  static const String minimalLightKey = 'minimal_light';
  static const String amoledBlackKey = 'amoled_black';
  static const String softFinanceKey = 'soft_finance';

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color secondaryColor = Color(0xFF14B8A6);
  static const Color accentColor = Color(0xFFF59E0B);

  static ThemeData themeFromKey(String key) {
    switch (key) {
      case amoledBlackKey:
        return amoledBlackTheme;
      case softFinanceKey:
        return softFinanceTheme;
      case minimalLightKey:
      default:
        return minimalLightTheme;
    }
  }

  static ThemeData _baseTheme({
    required Brightness brightness,
    required Color scaffold,
    required Color card,
    required Color text,
    required Color subText,
    required Color navBg,
    required Color inputFill,
    required Color border,
    required Color primary,
    required Color secondary,
  }) {
    final isDark = brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        primary: primary,
        secondary: secondary,
        brightness: brightness,
      ),
      scaffoldBackgroundColor: scaffold,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: text,
        centerTitle: false,
        elevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: text,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: text,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: subText,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: primary,
        unselectedItemColor: subText,
        backgroundColor: navBg,
        elevation: 0,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: isDark ? 0 : 6,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        labelStyle: TextStyle(color: subText),
        hintStyle: TextStyle(color: subText.withValues(alpha: 0.7)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: primary,
        textColor: text,
      ),
      dividerColor: border,
      fontFamily: 'sans-serif',
    );
  }

  static final ThemeData minimalLightTheme = _baseTheme(
    brightness: Brightness.light,
    scaffold: const Color(0xFFF5F8FC),
    card: Colors.white,
    text: const Color(0xFF0F172A),
    subText: const Color(0xFF64748B),
    navBg: Colors.white,
    inputFill: const Color(0xFFF8FAFC),
    border: const Color(0xFFE2E8F0),
    primary: const Color(0xFF0F766E),
    secondary: const Color(0xFF14B8A6),
  );

  static final ThemeData amoledBlackTheme = _baseTheme(
    brightness: Brightness.dark,
    scaffold: const Color(0xFF000000),
    card: const Color(0xFF0B0B0B),
    text: const Color(0xFFF8FAFC),
    subText: const Color(0xFF94A3B8),
    navBg: const Color(0xFF050505),
    inputFill: const Color(0xFF0D1117),
    border: const Color(0xFF1E293B),
    primary: const Color(0xFF22C55E),
    secondary: const Color(0xFF4ADE80),
  );

  static final ThemeData softFinanceTheme = _baseTheme(
    brightness: Brightness.light,
    scaffold: const Color(0xFFF2F4F7),
    card: const Color(0xFFFFFFFF),
    text: const Color(0xFF111827),
    subText: const Color(0xFF6B7280),
    navBg: const Color(0xFFFFFFFF),
    inputFill: const Color(0xFFF8FAFC),
    border: const Color(0xFFD1D5DB),
    primary: const Color(0xFF0F766E),
    secondary: const Color(0xFF0EA5A4),
  );
}
