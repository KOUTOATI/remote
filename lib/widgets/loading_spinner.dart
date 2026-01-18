import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

/// Loading spinner widget
class LoadingSpinner extends StatelessWidget {
  final String? message;
  final Color color;
  final double size;

  const LoadingSpinner({
    Key? key,
    this.message,
    this.color = AppColors.primary,
    this.size = 50,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              strokeWidth: 4,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          if (message != null) ...[
            SizedBox(height: AppSizes.spaceM),
            Text(
              message!,
              style: const TextStyle(
                color: AppColors.grey,
                fontSize: AppSizes.fontM,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
