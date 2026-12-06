import 'package:flutter/material.dart';
class AppColors {
  AppColors._();

  // ── Surfaces ──────────────────────────────────────────────
  static const Color background = Color(0xFFF7F9FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFE7EDF7);
  static const Color track = Color(0xFFE3EBF8);

  // ── Text ──────────────────────────────────────────────────
  static const Color ink = Color(0xFF0B1A33); // headings
  static const Color ink2 = Color(0xFF4A5872); // body
  static const Color ink3 = Color(0xFF8593AC); // muted
  static const Color ink4 = Color(0xFFA9B5C9); // faint

  // ── Brand ─────────────────────────────────────────────────
  static const Color blue = Color(0xFF2563EB);
  static const Color blueDeep = Color(0xFF0B3F8F);
  static const Color blueLight = Color(0xFF5E9CF8);
  static const Color blueSoft = Color(0xFF7FB2F7);
  static const Color blueWash = Color(0xFFBFD9FB);

  static const Color bannerFrom = Color(0xFFEDF4FF);
  static const Color bannerTo = Color(0xFFF8FBFF);
  static const Color bannerBorder = Color(0xFFDCE8FB);

  static const Color notice = Color(0xFFEF4444);

  // ── Shadows ───────────────────────────────────────────────
  static List<BoxShadow> get soft => [
        BoxShadow(
          color: const Color(0xFF0B1A33).withOpacity(0.05),
          blurRadius: 3,
          offset: const Offset(0, 1),
        ),
        BoxShadow(
          color: const Color(0xFF0B1A33).withOpacity(0.07),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get lifted => [
        BoxShadow(
          color: const Color(0xFF0B1A33).withOpacity(0.08),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
        BoxShadow(
          color: const Color(0xFF0B1A33).withOpacity(0.14),
          blurRadius: 38,
          offset: const Offset(0, 18),
        ),
      ];

  static List<BoxShadow> glow(Color c) => [
        BoxShadow(
          color: c.withOpacity(0.36),
          blurRadius: 14,
          offset: const Offset(0, 5),
        ),
      ];
}
