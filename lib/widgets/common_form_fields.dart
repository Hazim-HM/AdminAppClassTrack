import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';

/// Reusable form field widgets to reduce code duplication across forms

class FormFieldWidgets {
  /// Standard text form field with consistent styling
  static Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    String? helperText,
    bool enabled = true,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int? maxLength,
  }) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      validator: validator,
      maxLength: maxLength,
      style: AppTextStyles.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        counterText: '',
        helperStyle: AppTextStyles.bodySmall.copyWith(
          color: AppColors.studentGradient[0],
        ),
        prefixIcon: Icon(icon, color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: enabled ? Colors.white : AppColors.backgroundLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.studentGradient[0], width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.accentRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.accentRed, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.border.withOpacity(0.5)),
        ),
      ),
    );
  }

  /// Disabled/Read-only field with faded styling for auto-generated fields
  static Widget buildDisabledTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    String? infoText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
            border: Border.all(
              color: const Color(0xFFE0E0E0),
              width: 1.5,
            ),
          ),
          child: TextFormField(
            controller: controller,
            enabled: false,
            style: AppTextStyles.bodyMedium.copyWith(
              color: const Color(0xFF9E9E9E),
              fontWeight: FontWeight.w400,
            ),
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              labelStyle: AppTextStyles.bodySmall.copyWith(
                color: const Color(0xFFBDBDBD),
                fontWeight: FontWeight.w500,
              ),
              prefixIcon: Icon(
                icon,
                color: const Color(0xFFBDBDBD),
              ),
              filled: false,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMD,
                vertical: AppDimensions.paddingMD,
              ),
            ),
          ),
        ),
        if (infoText != null) ...[
          const SizedBox(height: AppDimensions.spaceXS),
          Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: Color(0xFFBDBDBD),
              ),
              const SizedBox(width: AppDimensions.spaceXS),
              Expanded(
                child: Text(
                  infoText,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: const Color(0xFF9E9E9E),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Department dropdown field
  static Widget buildDepartmentDropdown({
    required TextEditingController controller,
    required void Function(String?) onChanged,
    bool required = false,
  }) {
    final departments = ['CS', 'IS', 'AI', 'BS'];

    // Only set value if it's in the list of valid departments
    final String? currentValue =
        controller.text.isEmpty || !departments.contains(controller.text)
            ? null
            : controller.text;

    return DropdownButtonFormField<String>(
      value: currentValue,
      decoration: InputDecoration(
        labelText: 'Department Code',
        prefixIcon:
            Icon(Icons.business_outlined, color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.studentGradient[0], width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.accentRed),
        ),
      ),
      items: departments.map((String dept) {
        return DropdownMenuItem<String>(
          value: dept,
          child: Text(dept),
        );
      }).toList(),
      onChanged: onChanged,
      validator: required
          ? (value) => value == null || value.isEmpty
              ? 'Please select a department'
              : null
          : null,
      hint: const Text('Select Department'),
    );
  }

  /// Major dropdown field
  static Widget buildMajorDropdown({
    required TextEditingController controller,
    required void Function(String?) onChanged,
    bool required = false,
  }) {
    final majors = ['CS', 'IS', 'AI', 'ALL'];

    // Only set value if it's in the list of valid majors
    final String? currentValue =
        controller.text.isEmpty || !majors.contains(controller.text)
            ? null
            : controller.text;

    return DropdownButtonFormField<String>(
      value: currentValue,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Major',
        prefixIcon:
            Icon(Icons.school_outlined, color: AppColors.studentGradient[0]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: BorderSide(color: AppColors.studentGradient[0], width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.accentRed),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          borderSide: const BorderSide(color: AppColors.accentRed, width: 2),
        ),
      ),
      items: majors.map((String major) {
        String displayName;
        switch (major) {
          case 'CS':
            displayName = 'CS - Computer Science';
            break;
          case 'IS':
            displayName = 'IS - Information Systems';
            break;
          case 'AI':
            displayName = 'AI - Artificial Intelligence';
            break;
          case 'ALL':
            displayName = 'ALL - General (Undecided)';
            break;
          default:
            displayName = major;
        }
        return DropdownMenuItem<String>(
          value: major,
          child: Text(
            displayName,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      selectedItemBuilder: (BuildContext context) {
        return majors.map((String major) {
          String displayName;
          switch (major) {
            case 'CS':
              displayName = 'CS - Computer Science';
              break;
            case 'IS':
              displayName = 'IS - Information Systems';
              break;
            case 'AI':
              displayName = 'AI - Artificial Intelligence';
              break;
            case 'ALL':
              displayName = 'ALL - General (Undecided)';
              break;
            default:
              displayName = major;
          }
          return Text(
            displayName,
            overflow: TextOverflow.ellipsis,
          );
        }).toList();
      },
      onChanged: onChanged,
      validator: required
          ? (value) =>
              value == null || value.isEmpty ? 'Please select a major' : null
          : null,
      hint: const Text('Select Major'),
    );
  }
}
