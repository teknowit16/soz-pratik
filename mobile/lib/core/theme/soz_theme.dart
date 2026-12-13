import 'package:material_ui/material_ui.dart';

/// Brand palette. Text on [violet], [ink] and [space] uses white; text on the
/// bright accents (sun, mint, lime, sky, coral) uses [ink] to keep WCAG AA.
abstract final class SozPalette {
  static const space = Color(0xFF16123F);
  static const spaceDeep = Color(0xFF0B0926);
  static const violet = Color(0xFF6C4CF5);
  static const violetDark = Color(0xFF4B2FD0);
  static const violetSoft = Color(0xFFEDE8FF);
  static const coral = Color(0xFFFF6B5B);
  static const sun = Color(0xFFFFC233);
  static const orange = Color(0xFFFF8A3D);
  static const mint = Color(0xFF1FCB97);
  static const sky = Color(0xFF3BA8FF);
  static const pink = Color(0xFFFF5FA2);
  static const lime = Color(0xFF9BDB3C);
  static const teal = Color(0xFF14B8A6);
  static const surface = Color(0xFFF7F5FF);
  static const card = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1C1A3A);
  static const muted = Color(0xFF5E5B7E);
  static const line = Color(0xFFE4E0F5);
  static const success = Color(0xFF0E9F6E);
  static const successSoft = Color(0xFFDDF7EC);
  static const warning = Color(0xFFB7791F);
  static const warningSoft = Color(0xFFFFF3D6);
  static const danger = Color(0xFFD93F45);
  static const dangerSoft = Color(0xFFFFE4E5);
}

/// Legacy names used by screens that predate the journey redesign.
abstract final class SozColors {
  static const paper = SozPalette.surface;
  static const ink = SozPalette.ink;
  static const green = SozPalette.violet;
  static const deep = SozPalette.space;
  static const mint = SozPalette.violetSoft;
  static const sand = SozPalette.warningSoft;
  static const muted = SozPalette.muted;
  static const line = SozPalette.line;
  static const error = SozPalette.danger;
}

/// Planet and galaxy colours referenced by name from curriculum JSON.
enum PlanetPalette {
  sky(Color(0xFF8FD3FF), Color(0xFF3BA8FF), Color(0xFF1767C2)),
  mint(Color(0xFF8BF0CF), Color(0xFF1FCB97), Color(0xFF0B7F5D)),
  sun(Color(0xFFFFE08A), Color(0xFFFFC233), Color(0xFFD98A00)),
  orange(Color(0xFFFFC29A), Color(0xFFFF8A3D), Color(0xFFC4521A)),
  coral(Color(0xFFFFB3AA), Color(0xFFFF6B5B), Color(0xFFC23A2C)),
  pink(Color(0xFFFFB0D3), Color(0xFFFF5FA2), Color(0xFFC22A6E)),
  violet(Color(0xFFC3B3FF), Color(0xFF7C5CFF), Color(0xFF4B2FD0)),
  teal(Color(0xFF86EADF), Color(0xFF14B8A6), Color(0xFF0B766B)),
  lime(Color(0xFFD5F59E), Color(0xFF9BDB3C), Color(0xFF5B8F14));

  const PlanetPalette(this.light, this.base, this.dark);

  final Color light;
  final Color base;
  final Color dark;

  LinearGradient get gradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [light, base, dark],
    stops: const [0, 0.55, 1],
  );

  static PlanetPalette? byName(String name) => values.asNameMap()[name];
}

/// Spacing, radii, motion and elevation tokens shared by all screens.
@immutable
final class SozTokens extends ThemeExtension<SozTokens> {
  const SozTokens({
    this.space1 = 4,
    this.space2 = 8,
    this.space3 = 12,
    this.space4 = 16,
    this.space5 = 24,
    this.space6 = 32,
    this.radiusSm = 12,
    this.radiusMd = 18,
    this.radiusLg = 26,
    this.radiusXl = 34,
    this.motionFast = const Duration(milliseconds: 160),
    this.motionMedium = const Duration(milliseconds: 320),
    this.motionSlow = const Duration(milliseconds: 650),
    this.cardShadow = const [
      BoxShadow(
        color: Color(0x1A4B2FD0),
        blurRadius: 24,
        offset: Offset(0, 10),
      ),
    ],
  });

  final double space1;
  final double space2;
  final double space3;
  final double space4;
  final double space5;
  final double space6;
  final double radiusSm;
  final double radiusMd;
  final double radiusLg;
  final double radiusXl;
  final Duration motionFast;
  final Duration motionMedium;
  final Duration motionSlow;
  final List<BoxShadow> cardShadow;

  /// Motion duration that honours the platform "reduce motion" setting.
  Duration motion(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  @override
  SozTokens copyWith() => this;

  @override
  SozTokens lerp(SozTokens? other, double t) => this;
}

extension SozThemeContext on BuildContext {
  SozTokens get tokens => Theme.of(this).extension<SozTokens>()!;
}

const sozFontFamily = 'Nunito';

ThemeData sozTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: SozPalette.violet,
    onPrimary: Colors.white,
    primaryContainer: SozPalette.violetSoft,
    onPrimaryContainer: SozPalette.violetDark,
    secondary: SozPalette.coral,
    onSecondary: SozPalette.ink,
    secondaryContainer: Color(0xFFFFE3DF),
    onSecondaryContainer: Color(0xFF7A231A),
    tertiary: SozPalette.mint,
    onTertiary: SozPalette.ink,
    tertiaryContainer: SozPalette.successSoft,
    onTertiaryContainer: Color(0xFF064E36),
    error: SozPalette.danger,
    onError: Colors.white,
    errorContainer: SozPalette.dangerSoft,
    onErrorContainer: Color(0xFF7A1A1E),
    surface: SozPalette.surface,
    onSurface: SozPalette.ink,
    onSurfaceVariant: SozPalette.muted,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Color(0xFFFBFAFF),
    surfaceContainer: Color(0xFFF1EEFC),
    surfaceContainerHigh: Color(0xFFEAE6FA),
    surfaceContainerHighest: Color(0xFFE2DDF7),
    outline: Color(0xFF8E8AB0),
    outlineVariant: SozPalette.line,
    inverseSurface: SozPalette.space,
    onInverseSurface: Colors.white,
    inversePrimary: Color(0xFFC3B3FF),
    shadow: Color(0xFF1C1A3A),
  );
  const tokens = SozTokens();
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    fontFamily: sozFontFamily,
    scaffoldBackgroundColor: SozPalette.surface,
    visualDensity: VisualDensity.standard,
  );
  final text = base.textTheme.apply(
    fontFamily: sozFontFamily,
    bodyColor: SozPalette.ink,
    displayColor: SozPalette.ink,
  );
  final shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(tokens.radiusMd),
  );
  return base.copyWith(
    extensions: const [tokens],
    textTheme: text.copyWith(
      displaySmall: text.displaySmall?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w900,
        height: 1.1,
        letterSpacing: -0.5,
      ),
      headlineMedium: text.headlineMedium?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        height: 1.15,
      ),
      headlineSmall: text.headlineSmall?.copyWith(
        fontSize: 23,
        fontWeight: FontWeight.w800,
        height: 1.2,
      ),
      titleLarge: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      titleSmall: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      bodyLarge: text.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: text.bodyMedium?.copyWith(height: 1.45),
      labelLarge: text.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 0.2,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: SozPalette.surface,
      foregroundColor: SozPalette.ink,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: text.titleMedium?.copyWith(
        fontWeight: FontWeight.w800,
        color: SozPalette.ink,
      ),
    ),
    cardTheme: CardThemeData(
      color: SozPalette.card,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusLg),
        side: const BorderSide(color: SozPalette.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: sozFontFamily,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 54),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        foregroundColor: SozPalette.violetDark,
        side: const BorderSide(color: SozPalette.line, width: 1.5),
        shape: shape,
        textStyle: const TextStyle(
          fontFamily: sozFontFamily,
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: SozPalette.violetDark,
        textStyle: const TextStyle(
          fontFamily: sozFontFamily,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: SozPalette.violetSoft,
      side: const BorderSide(color: SozPalette.line),
      labelStyle: const TextStyle(
        fontFamily: sozFontFamily,
        fontWeight: FontWeight.w700,
        color: SozPalette.ink,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        borderSide: const BorderSide(color: SozPalette.line, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
        borderSide: const BorderSide(color: SozPalette.violet, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: SozPalette.violetSoft,
      height: 72,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontFamily: sozFontFamily,
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w800
              : FontWeight.w600,
          color: states.contains(WidgetState.selected)
              ? SozPalette.violetDark
              : SozPalette.muted,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: SozPalette.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(tokens.radiusXl),
        ),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusLg),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: SozPalette.space,
      contentTextStyle: const TextStyle(
        fontFamily: sozFontFamily,
        color: Colors.white,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: SozPalette.violet,
      linearTrackColor: SozPalette.violetSoft,
    ),
    sliderTheme: base.sliderTheme.copyWith(
      activeTrackColor: SozPalette.violet,
      inactiveTrackColor: SozPalette.violetSoft,
      thumbColor: SozPalette.violet,
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: SozPalette.violetDark,
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    ),
    dividerTheme: const DividerThemeData(color: SozPalette.line, space: 1),
  );
}
