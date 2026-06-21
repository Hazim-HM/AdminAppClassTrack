import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';

/// Reusable error state widget for list screens
class ErrorStateWidget extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorStateWidget({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: AppColors.accentRed),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            'Error',
            style: AppTextStyles.titleLarge.copyWith(color: AppColors.accentRed),
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingLG),
            child: Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          ElevatedButton.icon(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
            ),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
