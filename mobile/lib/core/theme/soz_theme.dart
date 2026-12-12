import 'package:material_ui/material_ui.dart';

abstract final class SozColors {
  static const paper = Color(0xFFF9F8F2);
  static const ink = Color(0xFF172F2B);
  static const green = Color(0xFF235A48);
  static const deep = Color(0xFF16382F);
  static const mint = Color(0xFFDCEADD);
  static const sand = Color(0xFFF5ECDA);
  static const muted = Color(0xFF4A6257);
  static const line = Color(0xFFD7E1D3);
  static const error = Color(0xFF973E2F);
}

ThemeData sozTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: SozColors.paper,
    colorScheme: const ColorScheme.light(
      primary: SozColors.green,
      onPrimary: Colors.white,
      secondaryContainer: SozColors.mint,
      onSecondaryContainer: SozColors.ink,
      surface: SozColors.paper,
      onSurface: SozColors.ink,
      outline: SozColors.muted,
      outlineVariant: SozColors.line,
      error: SozColors.error,
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: const TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 41,
        color: SozColors.ink,
        height: 1.08,
      ),
      headlineMedium: const TextStyle(
        fontFamily: 'Fraunces',
        fontSize: 34,
        color: SozColors.ink,
        height: 1.12,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: SozColors.paper,
      foregroundColor: SozColors.ink,
      titleTextStyle: TextStyle(
        color: SozColors.ink,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 50),
        side: const BorderSide(color: SozColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: SozColors.line),
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: SozColors.mint,
      height: 70,
    ),
  );
}
