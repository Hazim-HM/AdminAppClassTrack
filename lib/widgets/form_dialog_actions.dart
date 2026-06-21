import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';

/// Reusable dialog actions (Cancel/Submit buttons) for all form dialogs
class FormDialogActions extends StatelessWidget {
  final VoidCallback onCancel;
  final VoidCallback onSubmit;
  final String submitText;
  final bool isLoading;
  final bool isEdit;

  const FormDialogActions({
    super.key,
    required this.onCancel,
    required this.onSubmit,
    this.submitText = 'Create',
    this.isLoading = false,
    this.isEdit = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingLG),
      decoration: const BoxDecoration(
        color: AppColors.backgroundLight,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(AppDimensions.radiusLG + 8),
          bottomRight: Radius.circular(AppDimensions.radiusLG + 8),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: onCancel,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLG,
                vertical: AppDimensions.paddingMD,
              ),
            ),
            child: const Text('Cancel'),
          ),
          const SizedBox(width: AppDimensions.spaceSM),
          ElevatedButton.icon(
            onPressed: isLoading ? null : onSubmit,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.studentGradient[0],
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingLG,
                vertical: AppDimensions.paddingMD,
              ),
              elevation: AppDimensions.elevationSM,
            ),
            icon: isLoading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Icon(isEdit ? Icons.check_rounded : Icons.add_rounded),
            label: Text(submitText),
          ),
        ],
      ),
    );
  }
}
