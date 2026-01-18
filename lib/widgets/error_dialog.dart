import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';

/// Error dialog widget
class ErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;
  final String dismissLabel;
  final String? retryLabel;

  const ErrorDialog({
    Key? key,
    this.title = 'Erreur',
    required this.message,
    this.onRetry,
    this.onDismiss,
    this.dismissLabel = AppStrings.ok,
    this.retryLabel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.error,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: Text(
        message,
        style: const TextStyle(
          color: AppColors.black,
          fontSize: AppSizes.fontM,
        ),
      ),
      actions: [
        if (onRetry != null)
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onRetry!();
            },
            child: Text(
              retryLabel ?? AppStrings.retry,
              style: const TextStyle(color: AppColors.primary),
            ),
          ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onDismiss?.call();
          },
          child: Text(
            dismissLabel,
            style: const TextStyle(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}

/// Show error dialog
void showErrorDialog(
  BuildContext context, {
  required String message,
  String title = 'Erreur',
  VoidCallback? onRetry,
  String? retryLabel,
}) {
  showDialog(
    context: context,
    builder: (context) => ErrorDialog(
      title: title,
      message: message,
      onRetry: onRetry,
      retryLabel: retryLabel,
    ),
  );
}
