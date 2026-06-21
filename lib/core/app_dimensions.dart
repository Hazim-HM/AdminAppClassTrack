/// Global dimension constants for spacing, sizing, and layout
///
/// This file contains ALL dimension values used throughout the application.
///
/// Usage:
/// ```dart
/// import 'package:admin_no_auth/core/app_dimensions.dart';
///
/// padding: EdgeInsets.all(AppDimensions.paddingMD)
/// ```
class AppDimensions {
  // Prevent instantiation
  AppDimensions._();

  // ==================== PADDING & MARGINS ====================

  /// Extra small padding/margin - 4px
  static const double paddingXS = 4.0;

  /// Small padding/margin - 8px
  static const double paddingSM = 8.0;

  /// Medium padding/margin - 16px (default)
  static const double paddingMD = 16.0;

  /// Large padding/margin - 24px
  static const double paddingLG = 24.0;

  /// Extra large padding/margin - 32px
  static const double paddingXL = 32.0;

  /// Extra extra large padding/margin - 48px
  static const double paddingXXL = 48.0;

  // ==================== BORDER RADIUS ====================

  /// Small radius - 4px
  static const double radiusXS = 4.0;

  /// Small radius - 8px
  static const double radiusSM = 8.0;

  /// Medium radius - 12px (default)
  static const double radiusMD = 12.0;

  /// Large radius - 16px
  static const double radiusLG = 16.0;

  /// Extra large radius - 24px
  static const double radiusXL = 24.0;

  /// Full circle radius - 999px
  static const double radiusFull = 999.0;

  // ==================== ICON SIZES ====================

  /// Small icon - 16px
  static const double iconSM = 16.0;

  /// Medium icon - 24px (default)
  static const double iconMD = 24.0;

  /// Large icon - 32px
  static const double iconLG = 32.0;

  /// Extra large icon - 48px
  static const double iconXL = 48.0;

  /// Extra extra large icon - 64px
  static const double iconXXL = 64.0;

  // ==================== ELEVATION ====================

  /// No elevation
  static const double elevationNone = 0.0;

  /// Small elevation - 2px
  static const double elevationSM = 2.0;

  /// Medium elevation - 4px (default)
  static const double elevationMD = 4.0;

  /// Large elevation - 8px
  static const double elevationLG = 8.0;

  /// Extra large elevation - 16px
  static const double elevationXL = 16.0;

  // ==================== BUTTON SIZES ====================

  /// Button height - small
  static const double buttonHeightSM = 36.0;

  /// Button height - medium (default)
  static const double buttonHeightMD = 48.0;

  /// Button height - large
  static const double buttonHeightLG = 56.0;

  // ==================== CARD SIZES ====================

  /// Card padding - 16px
  static const double cardPadding = 16.0;

  /// Card margin - 12px
  static const double cardMargin = 12.0;

  // ==================== AVATAR SIZES ====================

  /// Avatar size - small
  static const double avatarSM = 32.0;

  /// Avatar size - medium
  static const double avatarMD = 48.0;

  /// Avatar size - large
  static const double avatarLG = 64.0;

  /// Avatar size - extra large
  static const double avatarXL = 96.0;

  // ==================== SPACING ====================

  /// Spacing between elements - extra small
  static const double spaceXS = 4.0;

  /// Spacing between elements - small
  static const double spaceSM = 8.0;

  /// Spacing between elements - medium
  static const double spaceMD = 16.0;

  /// Spacing between elements - large
  static const double spaceLG = 24.0;

  /// Spacing between elements - extra large
  static const double spaceXL = 32.0;
}
