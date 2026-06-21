import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../models/models.dart';

/// Card widget for a single offered course
class CourseOfferingCard extends StatelessWidget {
  final CourseOffering offering;
  final VoidCallback? onTap;

  const CourseOfferingCard({
    super.key,
    required this.offering,
    this.onTap,
  });

  // Color based on level
  List<Color> get _gradientColors {
    switch (offering.academicLevel) {
      case 1:
        return AppColors.studentGradient;
      case 2:
        return AppColors.courseGradient;
      case 3:
        return AppColors.facultyGradient;
      case 4:
        return AppColors.taGradient;
      default:
        return AppColors.departmentGradient;
    }
  }

  Color get _semesterColor {
    final s = offering.semester?.toUpperCase() ?? '';
    if (s.contains('FALL')) return AppColors.primaryOrange;
    if (s.contains('SPRING')) return AppColors.accentGreen;
    if (s.contains('SUMMER')) return AppColors.accentBlue;
    return AppColors.secondaryPurple;
  }

  @override
  Widget build(BuildContext context) {
    final colors = _gradientColors;

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        boxShadow: [
          BoxShadow(
            color: colors[0].withOpacity(0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(colors),
              _buildBody(),
            ],
          ),
        ),
      ),
    );
  }

  /// Gradient header with course name + semester badge
  Widget _buildHeader(List<Color> colors) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMD,
        vertical: AppDimensions.paddingSM + 4,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppDimensions.radiusLG),
          topRight: Radius.circular(AppDimensions.radiusLG),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.paddingSM),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offering.courseName,
                  style: AppTextStyles.titleMedium.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  offering.courseCode,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (offering.semester != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingSM,
                vertical: AppDimensions.paddingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
                border: Border.all(color: Colors.white.withOpacity(0.4)),
              ),
              child: Text(
                offering.semester!,
                style: AppTextStyles.labelSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Body with level, major, credits, lab, dept, offering counts
  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.paddingMD),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Level + Major row
          Row(
            children: [
              if (offering.academicLevel != null)
                _buildBadge(
                  icon: Icons.school_rounded,
                  label: 'Level ${offering.academicLevel}',
                  color: _gradientColors[0],
                ),
              if (offering.academicLevel != null && offering.major != null)
                const SizedBox(width: AppDimensions.spaceSM),
              if (offering.major != null)
                Expanded(
                  child: _buildBadge(
                    icon: Icons.category_rounded,
                    label: offering.major!,
                    color: AppColors.secondaryPurple,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSM),

          // Credits + Lab + Department
          Wrap(
            spacing: AppDimensions.spaceSM,
            runSpacing: AppDimensions.spaceSM,
            children: [
              _buildInfoChip(
                icon: Icons.stars_rounded,
                text: '${offering.creditHours} Credit Hrs',
                color: AppColors.accentBlue,
              ),
              if (offering.hasLab == 'YES')
                _buildInfoChip(
                  icon: Icons.science_rounded,
                  text: 'Has Lab',
                  color: AppColors.accentGreen,
                ),
              if (offering.depCode != null)
                _buildInfoChip(
                  icon: Icons.business_rounded,
                  text: offering.depCode!,
                  color: AppColors.textLight,
                ),
            ],
          ),

          // Only show offering stats if any exist
          if (offering.lectureCount > 0 || offering.sectionCount > 0) ...[
            const SizedBox(height: AppDimensions.spaceSM),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: AppDimensions.spaceSM),
            Row(
              children: [
                if (offering.lectureCount > 0)
                  Expanded(
                    child: _buildOfferingCount(
                      icon: Icons.cast_for_education_rounded,
                      label: 'Lectures',
                      count: offering.lectureCount,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                if (offering.lectureCount > 0 && offering.sectionCount > 0)
                  const SizedBox(width: AppDimensions.spaceSM),
                if (offering.sectionCount > 0)
                  Expanded(
                    child: _buildOfferingCount(
                      icon: Icons.groups_rounded,
                      label: 'Sections',
                      count: offering.sectionCount,
                      color: AppColors.accentGreen,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSM,
        vertical: AppDimensions.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSM,
        vertical: AppDimensions.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferingCount({
    required IconData icon,
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingSM,
        vertical: AppDimensions.paddingXS + 2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            '$count $label',
            style: AppTextStyles.labelMedium.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
