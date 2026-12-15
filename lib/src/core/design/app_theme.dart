import 'package:flutter/material.dart';

abstract final class AppColors {
  static const sky = Color(0xFF2254DB);
  static const skyDark = Color(0xFF1F51D6);
  static const skySoft = Color(0xFFEAF1FF);
  static const canvas = Color(0xFFF6F9FC);
  static const ink = Color(0xFF142441);
  static const muted = Color(0xFF536781);
  static const border = Color(0xFFE1E7F0);
  static const success = Color(0xFF007761);
  static const warning = Color(0xFF99550B);

  // Platform A. The notebook has an independent paper and ink palette.
  static const night = Color(0xFF10171C);
  static const darkAccent = Color(0xFFA5C4FF);
  static const darkPanel = Color(0xFF1E2C40);
  static const darkMuted = Color(0xFFB5C3D8);
  static const darkSoft = Color(0xFF223960);
  static const darkInk = Color(0xFFF1F5FF);

  // Keep large surfaces calmer than the interactive accents.
  static Color hero(BuildContext context) =>
      isDark(context) ? const Color(0xFF163A91) : const Color(0xFF365CB3);

  static Color panel(BuildContext context) =>
      isDark(context) ? darkPanel : const Color(0xFFF3F6FB);

  static Color positive(BuildContext context) =>
      isDark(context) ? const Color(0xFF5DE6C4) : success;

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color accent(BuildContext context) =>
      isDark(context) ? AppColors.darkAccent : skyDark;

  static Color softSurface(BuildContext context) =>
      isDark(context) ? AppColors.darkSoft : skySoft;

  static Color fieldSurface(BuildContext context) =>
      isDark(context) ? AppColors.darkPanel : Colors.white;

  static Color mutedText(BuildContext context) =>
      isDark(context) ? AppColors.darkMuted : muted;

  static Color outline(BuildContext context) =>
      isDark(context) ? const Color(0xFF43556E) : border;

  // Shared two-pane tool surfaces, matching the approved contactless browser.
  static Color toolRegionBackground(BuildContext context) =>
      isDark(context) ? const Color(0xFF182229) : Colors.white;
  static Color toolHeaderBackground(BuildContext context) =>
      isDark(context) ? const Color(0xFF1A2D48) : const Color(0xFFEAF1FF);

  static Color toolListBackground(BuildContext context) =>
      isDark(context) ? AppColors.night : const Color(0xFFF1F6FA);
}

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final accent = isDark ? AppColors.darkAccent : AppColors.skyDark;
    final surface = isDark ? AppColors.night : AppColors.canvas;
    final text = isDark ? AppColors.darkInk : AppColors.ink;
    final muted = isDark ? AppColors.darkMuted : AppColors.muted;
    final pale = isDark ? AppColors.darkSoft : AppColors.skySoft;
    final divider = isDark ? const Color(0xFF32445A) : AppColors.border;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.sky,
          brightness: brightness,
        ).copyWith(
          primary: accent,
          onPrimary: isDark ? AppColors.ink : Colors.white,
          primaryContainer: pale,
          onPrimaryContainer: accent,
          surface: isDark ? AppColors.night : Colors.white,
          onSurface: text,
          onSurfaceVariant: muted,
          outlineVariant: divider,
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      // Avoid the shader-heavy default InkSparkle so touch feedback remains
      // smooth on lower-end Android GPUs as well as segmented controls.
      splashFactory: InkRipple.splashFactory,
      scaffoldBackgroundColor: surface,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: text,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          color: text,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF182229) : Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: divider),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor: scheme.surface,
        indicatorColor: pale,
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 23,
            color: states.contains(WidgetState.selected) ? accent : muted,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            color: states.contains(WidgetState.selected) ? accent : muted,
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w600,
          );
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          // InkSparkle can stutter on some Android GPUs. InkRipple keeps
          // segmented control feedback smooth and consistent across devices.
          animationDuration: const Duration(milliseconds: 220),
          overlayColor: WidgetStatePropertyAll(
            scheme.primary.withValues(alpha: isDark ? .18 : .12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          // Filled actions use white text in both themes.
          backgroundColor: AppColors.skyDark,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: accent,
          side: BorderSide(
            color: isDark ? const Color(0xFF607782) : AppColors.border,
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? AppColors.darkPanel : Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF182229) : Colors.white,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accent, width: 1.6),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: divider),
        ),
      ),
      textTheme: ThemeData(
        brightness: brightness,
      ).textTheme.apply(bodyColor: text, displayColor: text),
    );
  }
}
