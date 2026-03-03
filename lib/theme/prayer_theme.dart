import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class PrayerTheme {
  static const Color obsidian = Color(0xFF071014);
  static const Color deepSea = Color(0xFF102127);
  static const Color parchment = Color(0xFFF8F0DE);
  static const Color sandstone = Color(0xFFE7D6B2);
  static const Color brass = Color(0xFFD8AB60);
  static const Color jade = Color(0xFF4B7B74);
  static const Color clay = Color(0xFFBC6A52);
  static const Color dusk = Color(0xFF1C2C34);
  static const Color linen = Color(0xFFF7F3EC);

  static TextTheme _textTheme(ColorScheme scheme) {
    return TextTheme(
      displayLarge: GoogleFonts.fraunces(
        fontSize: 52,
        height: 1,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      displayMedium: GoogleFonts.fraunces(
        fontSize: 44,
        height: 1.02,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      displaySmall: GoogleFonts.fraunces(
        fontSize: 36,
        height: 1.05,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineLarge: GoogleFonts.fraunces(
        fontSize: 32,
        height: 1.08,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineMedium: GoogleFonts.fraunces(
        fontSize: 28,
        height: 1.12,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      headlineSmall: GoogleFonts.fraunces(
        fontSize: 24,
        height: 1.16,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleLarge: GoogleFonts.fraunces(
        fontSize: 22,
        height: 1.16,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleMedium: GoogleFonts.workSans(
        fontSize: 16,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
      titleSmall: GoogleFonts.workSans(
        fontSize: 13,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: scheme.onSurfaceVariant,
      ),
      bodyLarge: GoogleFonts.workSans(
        fontSize: 15,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      bodyMedium: GoogleFonts.workSans(
        fontSize: 13.5,
        height: 1.55,
        fontWeight: FontWeight.w500,
        color: scheme.onSurface,
      ),
      bodySmall: GoogleFonts.workSans(
        fontSize: 12,
        height: 1.45,
        fontWeight: FontWeight.w500,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: GoogleFonts.workSans(
        fontSize: 13,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
        color: scheme.onSurface,
      ),
      labelMedium: GoogleFonts.workSans(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: scheme.onSurfaceVariant,
      ),
      labelSmall: GoogleFonts.workSans(
        fontSize: 10,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: brass,
      onPrimary: obsidian,
      secondary: jade,
      onSecondary: parchment,
      tertiary: clay,
      onTertiary: parchment,
      error: Color(0xFFFF957C),
      onError: obsidian,
      surface: Color(0xFF0E171B),
      onSurface: parchment,
      onSurfaceVariant: Color(0xFFB8B3A4),
      primaryContainer: Color(0xFF40301B),
      onPrimaryContainer: Color(0xFFFFE8BC),
      secondaryContainer: Color(0xFF173A3A),
      onSecondaryContainer: Color(0xFFD4FFF5),
      tertiaryContainer: Color(0xFF47261E),
      onTertiaryContainer: Color(0xFFFFD7CC),
      outline: Color(0xFF595C59),
      outlineVariant: Color(0xFF263138),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: parchment,
      onInverseSurface: obsidian,
      inversePrimary: Color(0xFF8E6A33),
      surfaceTint: brass,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: obsidian,
      textTheme: _textTheme(scheme),
      dividerColor: scheme.outlineVariant,
    );

    return base.copyWith(
      splashFactory: NoSplash.splashFactory,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface.withValues(alpha: 0.9),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: base.textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          textStyle: base.textTheme.labelLarge,
          side: BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: scheme.surface.withValues(alpha: 0.75),
        selectedColor: scheme.secondaryContainer,
        disabledColor: scheme.surface,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: base.textTheme.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStatePropertyAll(base.textTheme.labelMedium!),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF0F191E).withValues(alpha: 0.92),
        hintStyle: base.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: base.textTheme.bodySmall,
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.primary.withValues(alpha: 0.75), width: 1.4),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          ),
          textStyle: WidgetStatePropertyAll(base.textTheme.labelLarge),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.selected)
                  ? scheme.primary.withValues(alpha: 0.75)
                  : scheme.outlineVariant,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primaryContainer.withValues(alpha: 0.9)
                : scheme.surface.withValues(alpha: 0.76),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurface,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : scheme.surface.withValues(alpha: 0.8),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.secondaryContainer,
        contentTextStyle: base.textTheme.bodyMedium?.copyWith(color: scheme.onSecondaryContainer),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF95631B),
      onPrimary: Colors.white,
      secondary: Color(0xFF336C66),
      onSecondary: Colors.white,
      tertiary: Color(0xFFA8533F),
      onTertiary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Color(0xFFFFFBF4),
      onSurface: Color(0xFF171614),
      onSurfaceVariant: Color(0xFF6D6559),
      primaryContainer: Color(0xFFF3DDAB),
      onPrimaryContainer: Color(0xFF302100),
      secondaryContainer: Color(0xFFD5EEE8),
      onSecondaryContainer: Color(0xFF0A211E),
      tertiaryContainer: Color(0xFFF6D5CB),
      onTertiaryContainer: Color(0xFF38130A),
      outline: Color(0xFF8F836C),
      outlineVariant: Color(0xFFE1D5BF),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: Color(0xFF211F1B),
      onInverseSurface: Color(0xFFF7F1E5),
      inversePrimary: Color(0xFFF5C36E),
      surfaceTint: Color(0xFF95631B),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: linen,
      textTheme: _textTheme(scheme),
      dividerColor: scheme.outlineVariant,
    );

    return base.copyWith(
      splashFactory: NoSplash.splashFactory,
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white.withValues(alpha: 0.82),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          elevation: 0,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          textStyle: base.textTheme.labelLarge,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          textStyle: base.textTheme.labelLarge,
          side: BorderSide(color: scheme.outline),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: Colors.white.withValues(alpha: 0.64),
        selectedColor: scheme.secondaryContainer,
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: base.textTheme.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        indicatorColor: scheme.secondaryContainer,
        labelTextStyle: WidgetStatePropertyAll(base.textTheme.labelMedium!),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.7),
        hintStyle: base.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        labelStyle: base.textTheme.bodySmall,
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide(color: scheme.primary.withValues(alpha: 0.75), width: 1.4),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          ),
          textStyle: WidgetStatePropertyAll(base.textTheme.labelLarge),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.selected)
                  ? scheme.primary.withValues(alpha: 0.75)
                  : scheme.outlineVariant,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primaryContainer.withValues(alpha: 0.85)
                : Colors.white.withValues(alpha: 0.64),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurface,
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? scheme.primary : scheme.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primaryContainer
              : Colors.white.withValues(alpha: 0.7),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.secondaryContainer,
        contentTextStyle: base.textTheme.bodyMedium?.copyWith(color: scheme.onSecondaryContainer),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
