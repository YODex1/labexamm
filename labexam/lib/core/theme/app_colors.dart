import 'package:flutter/material.dart';

/// Raw brand colors used across TaskMate.
abstract final class AppColors {
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDeep = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFF6FA0FF);
  static const Color lavender = Color(0xFFC9DCFF);
  static const Color lavenderSoft = Color(0xFFE8F1FF);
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

  static const Color lightBackground = Color(0xFFF7F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF2EFFA);
  static const Color lightText = Color(0xFF171529);
  static const Color lightMuted = Color(0xFF7D7994);
  static const Color lightBorder = Color(0xFFEBE7F4);

  static const Color darkBackground = Color(0xFF0C0D15);
  static const Color darkSurface = Color(0xFF161824);
  static const Color darkSurfaceAlt = Color(0xFF1E2030);
  static const Color darkElevated = Color(0xFF242639);
  static const Color darkText = Color(0xFFF4F2FC);
  static const Color darkMuted = Color(0xFF9D9AB4);
  static const Color darkBorder = Color(0xFF2B2D40);

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4885FF), Color(0xFF1D4ED8)],
  );

  static const LinearGradient violetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5B94FF), Color(0xFF2563EB), Color(0xFF1B44C4)],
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
    colors: [Color(0xFF232543), Color(0xFF151627)],
  );
}
