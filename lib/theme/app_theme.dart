import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Memory AI — Dark Futuristic Design System
class AppTheme {
  AppTheme._();

  // ─── Core Colors ───────────────────────────────────────────────
  static const Color neonGreen = Color(0xFFC8F542);
  static const Color neonGreenDark = Color(0xFFA8D535);
  static const Color darkBg = Color(0xFF0A0A0F);
  static const Color darkSurface = Color(0xFF111118);
  static const Color darkCard = Color(0xFF1A1A24);
  static const Color darkCardLight = Color(0xFF22222E);
  static const Color darkNavbar = Color(0xFF1E1E28);
  static const Color borderSubtle = Color(0xFF2A2A38);

  // ─── Text Colors ───────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8A8A9A);
  static const Color textTertiary = Color(0xFF5A5A6A);

  // ─── Category Colors (adjusted for dark theme) ─────────────────
  static const Color categoryWork = Color(0xFF5B9BF6);
  static const Color categoryRecipe = Color(0xFFFFAA44);
  static const Color categoryIdea = Color(0xFF4ADE80);
  static const Color categoryTravel = Color(0xFFF87171);
  static const Color categoryReceipt = Color(0xFFA78BFA);
  static const Color categoryLink = Color(0xFF2DD4BF);
  static const Color categoryNote = Color(0xFF818CF8);
  static const Color categoryGeneral = Color(0xFF9CA3AF);

  // ─── Radius ────────────────────────────────────────────────────
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 16.0;
  static const double radiusLarge = 20.0;
  static const double radiusXL = 24.0;
  static const double radiusXXL = 28.0;

  // ─── Glow Shadows ──────────────────────────────────────────────
  static List<BoxShadow> neonGlow({double opacity = 0.4, double blur = 20.0}) {
    return [BoxShadow(color: neonGreen.withOpacity(opacity), blurRadius: blur, spreadRadius: 0)];
  }

  static List<BoxShadow> subtleGlow({Color? color, double opacity = 0.15, double blur = 16.0}) {
    return [BoxShadow(color: (color ?? neonGreen).withOpacity(opacity), blurRadius: blur, spreadRadius: 0)];
  }

  static List<BoxShadow> cardShadow = [
    BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 24, offset: const Offset(0, 8)),
  ];

  // ─── Category Color Resolver ───────────────────────────────────
  static Color getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'work':
        return categoryWork;
      case 'recipe':
        return categoryRecipe;
      case 'idea':
      case 'ideas':
        return categoryIdea;
      case 'travel':
        return categoryTravel;
      case 'receipt':
      case 'receipts':
        return categoryReceipt;
      case 'link':
        return categoryLink;
      case 'note':
      case 'notes':
        return categoryNote;
      default:
        return categoryGeneral;
    }
  }

  // ─── Text Styles ───────────────────────────────────────────────
  static const TextStyle headingLarge = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.8,
    color: textPrimary,
  );

  static const TextStyle headingMedium = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
    color: textPrimary,
  );

  static const TextStyle headingSmall = TextStyle(
    fontSize: 19,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle bodyMedium = TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textSecondary);

  static const TextStyle bodySmall = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: textTertiary);

  static const TextStyle caption = TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: textTertiary);

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: textSecondary,
    letterSpacing: 1.2,
  );

  // ─── Light Theme Colors ────────────────────────────────────────
  static const Color lightBg = Color(0xFFF5F5F7);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF0F0F3);
  static const Color lightCardLight = Color(0xFFE8E8ED);
  static const Color lightNavbar = Color(0xFFF8F8FA);
  static const Color lightBorderSubtle = Color(0xFFE0E0E6);
  static const Color lightTextPrimary = Color(0xFF1A1A1F);
  static const Color lightTextSecondary = Color(0xFF6E6E7A);
  static const Color lightTextTertiary = Color(0xFF9E9EAC);

  // ─── Context-Aware Adaptive Helpers ────────────────────────────
  static bool isDarkMode(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bg(BuildContext context) =>
      isDarkMode(context) ? darkBg : lightBg;
  static Color surface(BuildContext context) =>
      isDarkMode(context) ? darkSurface : lightSurface;
  static Color card(BuildContext context) =>
      isDarkMode(context) ? darkCard : lightCard;
  static Color cardAlt(BuildContext context) =>
      isDarkMode(context) ? const Color(0xFF141418) : Colors.white;
  static Color border(BuildContext context) =>
      isDarkMode(context)
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.06);
  static Color tp(BuildContext context) =>
      isDarkMode(context) ? textPrimary : lightTextPrimary;
  static Color ts(BuildContext context) =>
      isDarkMode(context) ? textSecondary : lightTextSecondary;
  static Color tt(BuildContext context) =>
      isDarkMode(context) ? textTertiary : lightTextTertiary;
  static Color iconBg(BuildContext context) =>
      isDarkMode(context)
          ? Colors.white.withOpacity(0.06)
          : Colors.black.withOpacity(0.05);
  static Color navbarBg(BuildContext context) =>
      isDarkMode(context) ? darkNavbar : lightNavbar;
  static Color subtleBg(BuildContext context) =>
      isDarkMode(context)
          ? Colors.white.withOpacity(0.04)
          : Colors.black.withOpacity(0.03);

  // ─── ThemeData Builders ────────────────────────────────────────
  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: neonGreen,
        brightness: Brightness.dark,
        surface: darkBg,
      ),
      scaffoldBackgroundColor: darkBg,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: darkCard,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: neonGreen,
        brightness: Brightness.light,
        surface: lightBg,
      ),
      scaffoldBackgroundColor: lightBg,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: lightCard,
      ),
      splashFactory: InkSparkle.splashFactory,
    );
  }
}
