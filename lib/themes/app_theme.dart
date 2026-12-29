import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const background = Color(0xFFF7F8F4);
  static const foreground = Color(0xFF1E2B23);
  static const card = Color(0xFFFFFFFF);
  static const muted = Color(0xFFEDF0EB);
  static const mutedForeground = Color(0xFF526156);
  static const primary = Color(0xFF203B2C);
  static const accent = Color(0xFFCBF180);
  static const income = Color(0xFF286343);
  static const expense = Color(0xFFA03937);
  static const sky = Color(0xFF78A0EE);
  static const amber = Color(0xFFE89958);
  static const warning = Color(0xFF77531A);
  static const pink = Color(0xFFE385A4);
  static const mint = Color(0xFF6CB88E);
  static const lavender = Color(0xFF9874E3);
  static const lime = Color(0xFFA8CE62);
  static const border = Color(0xFFE3E9E1);
  static const selected = Color(0xFFEAF3DC);
  static const selectedForeground = Color(0xFF335122);
  static const forest = Color(0xFF203B2C);
  static const leaf = Color(0xFF286343);
  static const cardShadow = Color(0x05243D2B);

  static const palette = <Color>[
    lavender,
    amber,
    mint,
    sky,
    pink,
    lime,
  ];
}

class AppTypography {
  static TextStyle mono({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) => GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    height: height,
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData.light(useMaterial3: true);

  final textTheme = GoogleFonts.plusJakartaSansTextTheme(
    base.textTheme,
  ).apply(bodyColor: AppColors.foreground, displayColor: AppColors.foreground);

  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.light(
      surface: AppColors.card,
      primary: AppColors.primary,
      secondary: AppColors.muted,
      error: AppColors.expense,
      surfaceContainerHighest: AppColors.muted,
      onSurface: AppColors.foreground,
      onPrimary: Colors.white,
      onSecondary: AppColors.foreground,
      onError: Colors.white,
      outline: AppColors.border,
    ),
    textTheme: textTheme,
    cardColor: AppColors.card,
    dividerColor: AppColors.border,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.foreground,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.card,
      modalBackgroundColor: AppColors.card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.muted,
      selectedColor: AppColors.selected,
      disabledColor: AppColors.muted,
      side: const BorderSide(color: AppColors.border),
      labelStyle: textTheme.labelMedium?.copyWith(
        color: AppColors.mutedForeground,
      ),
      secondaryLabelStyle: textTheme.labelMedium?.copyWith(
        color: AppColors.selectedForeground,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.muted,
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.mutedForeground.withValues(alpha: 0.6),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.mutedForeground,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(
          color: AppColors.primary.withValues(alpha: 0.6),
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: AppColors.expense),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    useMaterial3: true,
  );
}
