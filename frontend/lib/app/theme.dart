import 'package:flutter/material.dart';

import '../widgets/landing/landing_light.dart';

class AppColors {
  // Main backgrounds
  static const Color background = Color(0xFF001000);
  static const Color sidebar = Color(0xFF0D0D0D);

  // Surface / cards
  static const Color surface = Color(0xFF0E2204);
  static const Color surfaceDark = Color(0xFF081504);

  // Brand / accent colors
  static const Color primary = Color(0xFF7BDF50);
  static const Color primaryDark = Color(0xFF124900);

  // Text
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Color(0xFFBFC7BC);
  static const Color textMuted = Color(0xFF7B8378);

  // Borders
  static const Color borderLight = Colors.white;
  static const Color borderPrimary = Color(0xFF7BDF50);

  // States
  static const Color success = Color(0xFF7BDF50);
  static const Color warning = Color(0xFFF2C94C);
  static const Color error = Color(0xFFEB5757);

  // Disabled
  static const Color disabled = Color(0xFF4B5548);
}

class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppRadius {
  static const double small = 8;
  static const double medium = 14;
  static const double large = 20;
  static const double extraLarge = 28;
}

class AppTheme {
  static final lightTheme = ThemeData(
    fontFamily: 'Arial',
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF287A16),
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFE2EBDE),
        disabledForegroundColor: const Color(0xFF53634F),
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF205D16),
        side: const BorderSide(color: Color(0xFF699662)),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
        ),
        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
    ),
    scaffoldBackgroundColor: const Color(0xFFF4F8F2),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF287A16),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE2F4DB),
      surface: Colors.white,
      onSurface: Color(0xFF10230D),
      onSurfaceVariant: Color(0xFF53634F),
      outlineVariant: Color(0xFFD6E4D1),
      error: Color(0xFFAA252E),
      errorContainer: Color(0xFFFFF2F2),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      filled: true,
      fillColor: Color(0xFFF7FBF5),
      hintStyle: TextStyle(color: Color(0xFF53634F)),
      labelStyle: TextStyle(color: Color(0xFF53634F)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.medium)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.medium)),
        borderSide: BorderSide(color: Color(0xFF94AB8D)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.medium)),
        borderSide: BorderSide(color: Color(0xFF287A16), width: 2),
      ),
    ),
  );

  static final darkTheme = _buildDarkTheme();
  static ThemeData _buildDarkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,

      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        surface: AppColors.surface,
        error: AppColors.error,
      ),

      fontFamily: 'Arial',

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 26,
          fontWeight: FontWeight.bold,
        ),
        titleLarge: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: AppColors.textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        bodySmall: TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.borderLight, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.medium),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.disabled),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.medium),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),

      dividerColor: AppColors.disabled,
    );
  }
}

extension WorkspaceColors on ColorScheme {
  bool get isLight => brightness == Brightness.light;
  Color get heading => isLight ? onSurface : AppColors.textPrimary;
  Color get description => isLight ? onSurfaceVariant : AppColors.textSecondary;
  Color get panelBorder => isLight ? outlineVariant : AppColors.disabled;
  Color get selection => isLight ? primaryContainer : AppColors.primaryDark;
  Color get buttonInk => isLight ? onPrimary : AppColors.background;
  List<Color> get mintBackground => const [
    Color(0xFFF4F8F2),
    Color(0xFFEAF5E6),
    Color(0xFFF7FAF5),
  ];
  List<Color> get mintPanel => [surface, inset];
  List<Color> get mintStrip => [inset, selection, inset];
  Color get canvas => isLight ? const Color(0xFFF4F8F2) : AppColors.background;
  Color get inset => isLight ? const Color(0xFFF7FBF5) : AppColors.surfaceDark;
  List<BoxShadow>? get panelShadow => isLight ? LandingLight.shadow : null;
  Color get workspaceSelection =>
      isLight ? const Color(0xFFCEF1D9) : selection;
  Color get workspaceIcon => isLight ? LandingLight.iconFill : selection;
  Color get sidebar =>
      isLight ? Colors.white : const Color(0xFF041304);
  Color get muted => isLight ? onSurfaceVariant : AppColors.textMuted;
  Color get caution => isLight ? const Color(0xFF805300) : AppColors.warning;
  Color get separator => isLight ? outlineVariant : Colors.white12;
}
