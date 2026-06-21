import 'package:flutter/material.dart';

/// Global color palette for the entire app
///
/// This file contains ALL color definitions used throughout the application.
///
/// Usage:
/// ```dart
/// import 'package:admin_no_auth/core/app_colors.dart';
///
/// color: AppColors.primaryBlue
/// ```
class AppColors {
  // Prevent instantiation
  AppColors._();

  // ==================== PRIMARY COLORS ====================

  /// Main brand color - Used for primary actions, headers, and key UI elements
  static const Color primaryBlue = Color(0xFF2563EB);

  /// Secondary brand color - Used for accents and secondary actions
  static const Color secondaryPurple = Color(0xFF8B5CF6);

  /// Tertiary brand color
  static const Color tertiaryPink = Color(0xFFEC4899);

  /// Orange accent
  static const Color primaryOrange = Color(0xFFF59E0B);

  /// Green accent
  static const Color primaryGreen = Color(0xFF10B981);

  // ==================== ACCENT COLORS ====================

  /// Success color - Used for positive feedback and success states
  static const Color accentGreen = Color(0xFF10B981);

  /// Error color - Used for errors, warnings, and destructive actions
  static const Color accentRed = Color(0xFFEF4444);

  /// Warning color - Used for warnings and caution states
  static const Color accentYellow = Color(0xFFF59E0B);

  /// Info color
  static const Color accentBlue = Color(0xFF3B82F6);

  // ==================== NEUTRAL COLORS ====================

  /// Primary text color for light theme
  static const Color textDark = Color(0xFF1E293B);

  /// Secondary text and subtle UI elements
  static const Color textLight = Color(0xFF64748B);

  /// Tertiary text (muted)
  static const Color textMuted = Color(0xFF94A3B8);

  /// Light theme background color
  static const Color backgroundLight = Color(0xFFF8FAFC);

  /// Card background
  static const Color cardBackground = Color(0xFFFFFFFF);

  /// Pure white
  static const Color white = Color(0xFFFFFFFF);

  /// Pure black
  static const Color black = Color(0xFF000000);

  /// Border color
  static const Color border = Color(0xFFE2E8F0);

  /// Divider color
  static const Color divider = Color(0xFFCBD5E1);

  // ==================== DARK THEME COLORS ====================

  /// Dark theme background
  static const Color darkBackground = Color(0xFF0F172A);

  /// Dark theme surface (cards, dialogs)
  static const Color darkSurface = Color(0xFF1E293B);

  /// Dark theme elevated cards
  static const Color darkCard = Color(0xFF334155);

  /// Dark theme border
  static const Color darkBorder = Color(0xFF475569);

  // ==================== GRADIENTS ====================

  /// Background gradient for home screen
  static const List<Color> backgroundGradient = [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
    Color(0xFFA78BFA),
  ];

  /// Primary gradient (blue tones)
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2563EB), Color(0xFF1E40AF)],
  );

  /// Purple gradient
  static const LinearGradient purpleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
  );

  /// Pink gradient
  static const LinearGradient pinkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEC4899), Color(0xFFDB2777)],
  );

  /// Orange gradient
  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
  );

  /// Green gradient
  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF059669)],
  );

  // ==================== ENTITY-SPECIFIC GRADIENTS ====================

  /// Students gradient - Blue
  static const List<Color> studentGradient = [
    Color(0xFF4F7CFF),
    Color(0xFF6B93FF)
  ];

  /// Faculty gradient - Purple
  static const List<Color> facultyGradient = [
    Color(0xFFB08FFF),
    Color(0xFFC5A9FF)
  ];

  /// TA gradient - Pink/Rose
  static const List<Color> taGradient = [Color(0xFFFF7AA5), Color(0xFFFF99BB)];

  /// Courses gradient - Orange/Amber
  static const List<Color> courseGradient = [
    Color(0xFFFFAA5A),
    Color(0xFFFFC285)
  ];

  /// Departments gradient - Teal/Cyan
  static const List<Color> departmentGradient = [
    Color(0xFF5DD5E8),
    Color(0xFF7FE3F0)
  ];

  /// Rooms gradient
  static const List<Color> roomGradient = [
    Color(0xFFF59E0B),
    Color(0xFFFCD34D)
  ];

  /// Time Slots gradient
  static const List<Color> timeSlotGradient = [
    Color(0xFF10B981),
    Color(0xFF34D399)
  ];

  // ==================== LEGACY COMPATIBILITY ====================

  /// Legacy gradient colors (for backward compatibility)
  static const Color gradientStart = Color(0xFF6366F1);
  static const Color gradientMiddle = Color(0xFF8B5CF6);
  static const Color gradientEnd = Color(0xFFA78BFA);

  static const Color studentPrimary = Color(0xFF667eea);
  static const Color studentSecondary = Color(0xFF764ba2);

  static const Color facultyPrimary = Color(0xFF8B5CF6);
  static const Color facultySecondary = Color(0xFFD946EF);

  static const Color taPrimary = Color(0xFFEC4899);
  static const Color taSecondary = Color(0xFFF472B6);

  static const Color coursePrimary = Color(0xFFF59E0B);
  static const Color courseSecondary = Color(0xFFFBBF24);

  static const Color departmentPrimary = Color(0xFF10B981);
  static const Color departmentSecondary = Color(0xFF34D399);

  static const Color roomPrimary = Color(0xFFF59E0B);
  static const Color roomSecondary = Color(0xFFFCD34D);

  static const Color timeSlotPrimary = Color(0xFF10B981);
  static const Color timeSlotSecondary = Color(0xFF34D399);

  /// Legacy card gradients
  static const List<Color> courseCardGradient = courseGradient;
  static const List<Color> taCardGradient = taGradient;
  static const List<Color> departmentCardGradient = departmentGradient;

  /// Legacy text colors
  static const Color tertiaryBlack = textDark;
  static const Color tertiaryLightGray = textLight;
  static const Color textWhite = white;
  static const Color textWhite70 = Color(0xB3FFFFFF);

  /// Legacy background
  static const Color backgroundColor = backgroundLight;
}
