import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/fonts.dart';
import '../constants/sizes.dart';

ThemeData getAppTheme() {
  final primarySwatch = createPrimarySwatch();

  return ThemeData(
    primarySwatch: primarySwatch,
    scaffoldBackgroundColor: AppColors.primaryLight,
    fontFamily: AppFonts.primaryFont, // Baloo 2 for rounded look
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontSize: Sizes.iconSize,
        fontWeight: FontWeight.w600,
      ),
    ),
    buttonTheme: ButtonThemeData(
      buttonColor: AppColors.buttonPrimary,
      textTheme: ButtonTextTheme.primary,
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        fontFamily: AppFonts.displayFont,
        color: AppColors.textPrimary,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppFonts.bodyFont,
        color: AppColors.textSecondary,
      ),
      titleLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        fontFamily: AppFonts.primaryFont,
        fontWeight: FontWeight.w400,
      ),
    ),
    colorScheme: ColorScheme.fromSwatch(
      primarySwatch: primarySwatch,
      accentColor: AppColors.secondary,
      errorColor: AppColors.error,
      backgroundColor: AppColors.primaryLight,
    ),
  );
}

MaterialColor createPrimarySwatch() {
  return const MaterialColor(0xFF0E7490, <int, Color>{
    50: Color(0xFFE6F1F3),
    100: Color(0xFFCEE3E8),
    200: Color(0xFF9EC7D2),
    300: Color(0xFF6EABBC),
    400: Color(0xFF3E8FA6),
    500: AppColors.primary,
    600: Color(0xFF0B5C73),
    700: Color(0xFF084556),
    800: Color(0xFF052E39),
    900: Color(0xFF02171C),
  });
}
