import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
 
class AppColors {
  static const background = Color(0xFF0C0C16);
  static const foreground = Color(0xFFF0F0FA);
  static const card = Color(0xFF13131F);
  static const muted = Color(0xFF1A1A28);
  static const mutedForeground = Color(0xFF7070A0);
  static const primary = Color(0xFF8B5CF6);
  static const accent = Color(0xFF7C3AED);
  static const income = Color(0xFF4ADE80);
  static const expense = Color(0xFFF87171);
  static const sky = Color(0xFF38BDF8);
  static const amber = Color(0xFFFBBF24);
  static const pink = Color(0xFFF472B6);
  static const mint = Color(0xFF34D399);
  static const lavender = Color(0xFFA78BFA);
  static const cyan = Color(0xFF7DD3FC);
  static const border = Color(0x12FFFFFF);
 
  static const palette = <Color>[
    income,
    primary,
    sky,
    amber,
    pink,
    mint,
    lavender,
    cyan,
  ];
}
 
ThemeData buildAppTheme() {
  final base = ThemeData.dark(useMaterial3: true);
 
  final textTheme = GoogleFonts.plusJakartaSansTextTheme(base.textTheme).apply(
    bodyColor: AppColors.foreground,
    displayColor: AppColors.foreground,
  );
 
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.card,
      primary: AppColors.primary,
      secondary: AppColors.muted,
      error: AppColors.expense,
      background: AppColors.background,
      onBackground: AppColors.foreground,
      onSurface: AppColors.foreground,
      onPrimary: Colors.white,
      onSecondary: AppColors.foreground,
      onError: Colors.black,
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
      selectedColor: AppColors.primary.withOpacity(0.16),
      disabledColor: AppColors.muted,
      side: const BorderSide(color: AppColors.border),
      labelStyle: textTheme.labelMedium?.copyWith(color: AppColors.foreground),
      secondaryLabelStyle:
          textTheme.labelMedium?.copyWith(color: AppColors.foreground),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.muted,
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: AppColors.mutedForeground.withOpacity(0.6),
      ),
      labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.mutedForeground),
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
        borderSide: BorderSide(color: AppColors.primary.withOpacity(0.6)),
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