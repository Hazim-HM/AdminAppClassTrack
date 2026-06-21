import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Global text styles for the entire app
///
/// This file contains ALL text style definitions.
///
/// Usage:
/// ```dart
/// import 'package:admin_no_auth/core/app_text_styles.dart';
///
/// style: AppTextStyles.headlineMedium
/// ```
class AppTextStyles {
  // Prevent instantiation
  AppTextStyles._();

  // ==================== HEADLINE STYLES ====================

  /// Headline Large - 32px, Bold
  /// Use for: Page titles, hero text
  static TextStyle get headlineLarge => GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        height: 1.2,
        letterSpacing: -0.5,
      );

  /// Headline Medium - 24px, Bold
  /// Use for: Section headers
  static TextStyle get headlineMedium => GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: AppColors.textDark,
        height: 1.3,
        letterSpacing: -0.3,
      );

  /// Headline Small - 20px, Semibold
  /// Use for: Subsection titles
  static TextStyle get headlineSmall => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        height: 1.4,
        letterSpacing: -0.2,
      );

  // ==================== TITLE STYLES ====================

  /// Title Large - 18px, Semibold
  /// Use for: Card headers
  static TextStyle get titleLarge => GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
        letterSpacing: -0.1,
      );

  /// Title Medium - 16px, Semibold
  /// Use for: List item titles
  static TextStyle get titleMedium => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      );

  /// Title Small - 14px, Semibold
  /// Use for: Small headers
  static TextStyle get titleSmall => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.textDark,
      );

  // ==================== BODY STYLES ====================

  /// Body Large - 16px, Regular
  /// Use for: Large paragraphs
  static TextStyle get bodyLarge => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: AppColors.textDark,
        height: 1.5,
      );

  /// Body Medium - 14px, Regular
  /// Use for: Main content (default)
  static TextStyle get bodyMedium => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textDark,
        height: 1.5,
      );

  /// Body Small - 12px, Regular
  /// Use for: Helper text, captions
  static TextStyle get bodySmall => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textLight,
        height: 1.5,
      );

  // ==================== LABEL STYLES ====================

  /// Label Large - 14px, Medium
  /// Use for: Form labels
  static TextStyle get labelLarge => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  /// Label Medium - 12px, Medium
  /// Use for: Tags, chips
  static TextStyle get labelMedium => GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textDark,
      );

  /// Label Small - 10px, Medium
  /// Use for: Tiny labels
  static TextStyle get labelSmall => GoogleFonts.inter(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        color: AppColors.textLight,
      );

  // ==================== BUTTON TEXT STYLE ====================

  /// Button Text - 16px, Semibold, White
  /// Use for: All button text
  static TextStyle get buttonText => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
        letterSpacing: 0.5,
      );

  /// Button Text Small - 14px, Semibold
  static TextStyle get buttonTextSmall => GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.white,
        letterSpacing: 0.3,
      );

  // ==================== DARK MODE VARIANTS ====================

  /// Dark mode headline large
  static TextStyle get headlineLargeDark => headlineLarge.copyWith(
        color: AppColors.white,
      );

  /// Dark mode headline medium
  static TextStyle get headlineMediumDark => headlineMedium.copyWith(
        color: AppColors.white,
      );

  /// Dark mode headline small
  static TextStyle get headlineSmallDark => headlineSmall.copyWith(
        color: AppColors.white,
      );

  /// Dark mode body large
  static TextStyle get bodyLargeDark => bodyLarge.copyWith(
        color: AppColors.white.withOpacity(0.87),
      );

  /// Dark mode body medium
  static TextStyle get bodyMediumDark => bodyMedium.copyWith(
        color: AppColors.white.withOpacity(0.87),
      );

  /// Dark mode body small
  static TextStyle get bodySmallDark => bodySmall.copyWith(
        color: AppColors.white.withOpacity(0.6),
      );
}
