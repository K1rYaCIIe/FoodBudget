import 'package:flutter/material.dart';

const Color lacquerRed = Color(0xFF781D27);
const Color vermilion = Color(0xFFB8322A);
const Color inkBlack = Color(0xFF251A19);
const Color antiqueGold = Color(0xFFD2AC68);
const Color parchment = Color(0xFFEDE1C9);
const Color paperWhite = Color(0xFFF7F1E6);
const Color bambooGreen = Color(0xFF52664A);

ThemeData buildFoodBudgetTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: lacquerRed,
    brightness: Brightness.light,
    primary: lacquerRed,

    secondary: antiqueGold,
    surface: paperWhite,
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'ComicSans',
    colorScheme: scheme,
    scaffoldBackgroundColor: paperWhite,
    appBarTheme: const AppBarTheme(
      backgroundColor: paperWhite,
      foregroundColor: inkBlack,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: const TextStyle(
        fontFamily: 'ComicSans',
        color: inkBlack,
        fontSize: 21,
        fontWeight: FontWeight.w700,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: inkBlack,
      contentTextStyle: const TextStyle(
        fontFamily: 'ComicSans',
        color: paperWhite,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFFFFFCF5),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE3D5BC)),
      ),
    ),
    textTheme: ThemeData.light().textTheme.apply(
      fontFamily: 'ComicSans',
      bodyColor: inkBlack,
      displayColor: inkBlack,
    ),
  );
}
