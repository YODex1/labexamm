import 'package:flutter/material.dart';

/// Raw brand colors used across TaskMate.
abstract final class AppColors {
  static const Color primary = Color(0xFF6C4DF6);
  static const Color primaryDeep = Color(0xFF5B3BE8);
  static const Color primaryLight = Color(0xFF9C86FF);
  static const Color lavender = Color(0xFFD8CCFF);
  static const Color lavenderSoft = Color(0xFFF0EBFF);
  static const Color mint = Color(0xFF2ED3A1);
  static const Color mintDeep = Color(0xFF14A87C);
  static const Color mintSoft = Color(0xFFD9F8ED);
  static const Color coral = Color(0xFFFF6B84);
  static const Color coralSoft = Color(0xFFFFE4E9);
  static const Color amber = Color(0xFFFFB020);
  static const Color amberSoft = Color(0xFFFFF1D6);
  static const Color sky = Color(0xFF4C9DFF);
  static const Color skySoft = Color(0xFFE3F0FF);
  static const Color teal = Color(0xFF24B8C4);
  static const Color tealSoft = Color(0xFFDDF7F9);

  static const Color lightBackground = Color(0xFFF8F6FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF3EFFC);
  static const Color lightText = Color(0xFF191627);
  static const Color lightMuted = Color(0xFF7B7591);
  static const Color lightBorder = Color(0xFFEAE4F6);

  static const Color darkBackground = Color(0xFF0D0C18);
  static const Color darkSurface = Color(0xFF171627);
  static const Color darkSurfaceAlt = Color(0xFF211F33);
  static const Color darkElevated = Color(0xFF2A2740);
  static const Color darkText = Color(0xFFF5F2FF);
  static const Color darkMuted = Color(0xFF9F9BB8);
  static const Color darkBorder = Color(0xFF322F47);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B6CFF), Color(0xFF5B3BE8)],
  );

  static const LinearGradient violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF9B7BFF), Color(0xFF6C4DF6), Color(0xFF4A2BD9)],
  );

  static const LinearGradient mintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF51E4B7), Color(0xFF1FC596)],
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF8FA3), Color(0xFFFF5C7C)],
  );

  static const LinearGradient duskGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2B2547), Color(0xFF15131F)],
  );
}
