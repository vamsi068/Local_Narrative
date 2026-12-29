import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  AppColors._();

  static const Color creamBg = Color(0xFFF7F1E7);
  static const Color creamCard = Color(0xFFFCF9F4);
  static const Color creamSoft = Color(0xFFF3EADA);
  static const Color creamPill = Color(0xFFEFE4D2);
  static const Color pureWhite = Color(0xFFFFFFFF);

  static const Color forest = Color(0xFF1E402E);
  static const Color forestDark = Color(0xFF183426);
  static const Color forestMid = Color(0xFF28503A);
  static const Color forestMuted = Color(0xFF355C45);

  static const Color terracotta = Color(0xFFC26735);
  static const Color terracottaDark = Color(0xFFA85426);
  static const Color terracottaSoft = Color(0xFFF3E2D4);
  static const Color starColor = Color(0xFFC86D3B);

  static const Color border = Color(0xFFE5DBC9);
  static const Color borderLight = Color(0xFFEDE4D6);
  static const Color divider = Color(0xFFE2D8C7);

  static const Color textPrimary = Color(0xFF1D3527);
  static const Color textBody = Color(0xFF4A463F);
  static const Color textMuted = Color(0xFF7A7368);
  static const Color openGreen = Color(0xFF2E854F);
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.creamBg,
      fontFamily: GoogleFonts.dmSans().fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.forest,
        primary: AppColors.forest,
        secondary: AppColors.terracotta,
        surface: AppColors.creamCard,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.creamBg.withValues(alpha: 0.45),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.forest, width: 1.4),
        ),
        hintStyle: GoogleFonts.dmSans(
          color: AppColors.textMuted.withValues(alpha: 0.75),
          fontSize: 13.5,
        ),
      ),
    );
  }

  static TextStyle serif({
    double size = 44,
    FontWeight weight = FontWeight.w500,
    FontStyle style = FontStyle.normal,
    Color color = AppColors.forest,
    double height = 1.12,
    double letterSpacing = -0.4,
  }) {
    return GoogleFonts.playfairDisplay(
      fontSize: size,
      fontWeight: weight,
      fontStyle: style,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle sans({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textBody,
    double height = 1.5,
    double letterSpacing = 0,
  }) {
    return GoogleFonts.dmSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

Color hexToColor(String hex, {Color fallback = AppColors.terracotta}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final value = int.tryParse('FF$cleaned', radix: 16);
    if (value != null) return Color(value);
  }
  return fallback;
}
