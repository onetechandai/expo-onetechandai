import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import 'app_colors.dart';

/// Plus Jakarta Sans throughout. Sizes are in [sp] so they scale with the
/// device, but each is clamped by the design's intent — a splash wordmark
/// should never become a paragraph on a tablet.
class AppText {
  AppText._();

  static TextStyle _base({
    required double size,
    required FontWeight weight,
    Color color = AppColors.ink,
    double? spacing,
    double? height,
  }) =>
      GoogleFonts.plusJakartaSans(
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: spacing,
        height: height,
      );

  // ── Splash ────────────────────────────────────────────────
  static TextStyle get splashWordmark => _base(
        size: 19.5.sp,
        weight: FontWeight.w800,
        spacing: -1.6,
        height: 1.0,
      );

  static TextStyle get splashTagline => _base(
        size: 8.5.sp,
        weight: FontWeight.w700,
        color: AppColors.ink3,
        spacing: 3.2,
      );

  // ── Hero ──────────────────────────────────────────────────
  static TextStyle get heroWelcome => _base(
        size: 15.sp,
        weight: FontWeight.w600,
        color: AppColors.ink2,
        spacing: -0.3,
        height: 1.2,
      );

  static TextStyle get heroBrand => _base(
        size: 28.sp,
        weight: FontWeight.w800,
        spacing: -1.5,
        height: 1.03,
      );

  static TextStyle get heroAccent => _base(
        size: 14.5.sp,
        weight: FontWeight.w800,
        color: AppColors.blue,
        spacing: -0.5,
        height: 1.2,
      );

  static TextStyle get heroSub => _base(
        size: 10.5.sp,
        weight: FontWeight.w600,
        color: AppColors.ink2,
      );

  // ── Cards ─────────────────────────────────────────────────
  static TextStyle badge(Color c) => _base(
        size: 8.5.sp,
        weight: FontWeight.w800,
        color: c,
        spacing: 0.5,
      );

  static TextStyle get cardTitle => _base(
        size: 11.sp,
        weight: FontWeight.w800,
        spacing: -0.3,
        height: 1.2,
      );

  static TextStyle get cardSub => _base(
        size: 8.5.sp,
        weight: FontWeight.w600,
        color: AppColors.ink2,
        height: 1.45,
      );

  static TextStyle get button => _base(
        size: 8.5.sp,
        weight: FontWeight.w800,
        color: Colors.white,
      );

  // ── Sheet ─────────────────────────────────────────────────
  static TextStyle stationLabel(Color c) => _base(
        size: 8.sp,
        weight: FontWeight.w800,
        color: c,
        spacing: 1.6,
      );

  static TextStyle get sheetTitle => _base(
        size: 14.5.sp,
        weight: FontWeight.w800,
        spacing: -0.4,
        height: 1.18,
      );

  static TextStyle get sheetBody => _base(
        size: 10.sp,
        weight: FontWeight.w600,
        color: AppColors.ink2,
        height: 1.7,
      );

  static TextStyle sheetLead(Color c) => _base(
        size: 10.sp,
        weight: FontWeight.w800,
        color: c,
        height: 1.7,
      );

  static TextStyle get listItem => _base(
        size: 9.5.sp,
        weight: FontWeight.w700,
        height: 1.5,
      );

  static TextStyle get credLabel => _base(
        size: 8.5.sp,
        weight: FontWeight.w700,
        color: AppColors.ink3,
      );

  static TextStyle get credValue => GoogleFonts.robotoMono(
        fontSize: 9.5.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      );

  static TextStyle get sectionCaps => _base(
        size: 7.5.sp,
        weight: FontWeight.w800,
        color: AppColors.ink3,
        spacing: 1.5,
      );

  // ── Misc ──────────────────────────────────────────────────
  static TextStyle get footnote => _base(
        size: 7.5.sp,
        weight: FontWeight.w600,
        color: AppColors.ink4,
        spacing: 0.8,
      );

  static TextStyle get stateTitle => _base(
        size: 12.sp,
        weight: FontWeight.w800,
      );

  static TextStyle get stateBody => _base(
        size: 9.5.sp,
        weight: FontWeight.w500,
        color: AppColors.ink2,
        height: 1.65,
      );
}
