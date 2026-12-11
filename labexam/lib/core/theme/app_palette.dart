import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic colors that adapt to the active brightness.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.border,
    required this.track,
    required this.primary,
    required this.primarySoft,
    required this.mint,
    required this.mintSoft,
    required this.coral,
    required this.coralSoft,
    required this.amber,
    required this.amberSoft,
    required this.sky,
    required this.skySoft,
    required this.teal,
    required this.tealSoft,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color border;
  final Color track;
  final Color primary;
  final Color primarySoft;
  final Color mint;
  final Color mintSoft;
  final Color coral;
  final Color coralSoft;
  final Color amber;
  final Color amberSoft;
  final Color sky;
  final Color skySoft;
  final Color teal;
  final Color tealSoft;
  final Color shadow;

  static const AppPalette light = AppPalette(
    background: Color.fromARGB(255, 79, 77, 87),
    surface: Color.fromARGB(255, 226, 224, 224),
    surfaceAlt: Color.fromARGB(255, 49, 21, 112),
    surfaceElevated: Colors.white,
    textPrimary: AppColors.lightText,
    textSecondary: AppColors.lightMuted,
    border: AppColors.lightBorder,
    track: Color(0xFFE9E5F3),
    primary: Color.fromARGB(255, 99, 66, 248),
    primarySoft: AppColors.lavenderSoft,
    mint: Color.fromARGB(255, 20, 119, 90),
    mintSoft: AppColors.mintSoft,
    coral: AppColors.coral,
    coralSoft: AppColors.coralSoft,
    amber: AppColors.amber,
    amberSoft: AppColors.amberSoft,
    sky: AppColors.sky,
    skySoft: AppColors.skySoft,
    teal: AppColors.teal,
    tealSoft: AppColors.tealSoft,
    shadow: Color(0x146C4DF6),
  );

  static const AppPalette dark = AppPalette(
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceAlt: AppColors.darkSurfaceAlt,
    surfaceElevated: AppColors.darkElevated,
    textPrimary: AppColors.darkText,
    textSecondary: AppColors.darkMuted,
    border: AppColors.darkBorder,
    track: Color(0xFF2B2D40),
    primary: Color(0xFFA78BFF),
    primarySoft: Color(0xFF28204A),
    mint: Color(0xFF4EE2B5),
    mintSoft: Color(0xFF163B32),
    coral: Color(0xFFFF8499),
    coralSoft: Color(0xFF3C1F28),
    amber: Color(0xFFFFC25C),
    amberSoft: Color(0xFF3B2E16),
    sky: Color(0xFF7FA9FF),
    skySoft: Color(0xFF1D2742),
    teal: Color(0xFF5AD4DD),
    tealSoft: Color(0xFF143236),
    shadow: Color(0x40000000),
  );

  bool get isDark => background.computeLuminance() < 0.2;

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? track,
    Color? primary,
    Color? primarySoft,
    Color? mint,
    Color? mintSoft,
    Color? coral,
    Color? coralSoft,
    Color? amber,
    Color? amberSoft,
    Color? sky,
    Color? skySoft,
    Color? teal,
    Color? tealSoft,
    Color? shadow,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      border: border ?? this.border,
      track: track ?? this.track,
      primary: primary ?? this.primary,
      primarySoft: primarySoft ?? this.primarySoft,
      mint: mint ?? this.mint,
      mintSoft: mintSoft ?? this.mintSoft,
      coral: coral ?? this.coral,
      coralSoft: coralSoft ?? this.coralSoft,
      amber: amber ?? this.amber,
      amberSoft: amberSoft ?? this.amberSoft,
      sky: sky ?? this.sky,
      skySoft: skySoft ?? this.skySoft,
      teal: teal ?? this.teal,
      tealSoft: tealSoft ?? this.tealSoft,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(covariant AppPalette? other, double t) {
    if (other == null) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      track: Color.lerp(track, other.track, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      mintSoft: Color.lerp(mintSoft, other.mintSoft, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      coralSoft: Color.lerp(coralSoft, other.coralSoft, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      amberSoft: Color.lerp(amberSoft, other.amberSoft, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      skySoft: Color.lerp(skySoft, other.skySoft, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      tealSoft: Color.lerp(tealSoft, other.tealSoft, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

extension AppPaletteX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
