import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';

/// Reusable delete confirmation dialog
class DeleteConfirmationDialog extends StatelessWidget {
  final String title;
  final String itemName;
  final String entityType;
  final VoidCallback onConfirm;

  const DeleteConfirmationDialog({
    super.key,
    required this.title,
    required this.itemName,
    required this.entityType,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      title: Row(
        children: [
          Icon(Icons.warning_rounded, color: AppColors.accentRed),
          const SizedBox(width: AppDimensions.spaceSM),
          Text(title),
        ],
      ),
      content: Text(
        'Are you sure you want to delete $itemName? This action cannot be undone.',
        style: AppTextStyles.bodyMedium,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentRed,
          ),
          onPressed: () {
            onConfirm();
            Navigator.pop(context);
          },
          child: const Text('Delete'),
        ),
      ],
    );
  }

  /// Show delete confirmation dialog
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String itemName,
    required String entityType,
    required VoidCallback onConfirm,
  }) {
    return showDialog(
      context: context,
      builder: (ctx) => DeleteConfirmationDialog(
        title: title,
        itemName: itemName,
        entityType: entityType,
        onConfirm: onConfirm,
      ),
    );
  }
}
