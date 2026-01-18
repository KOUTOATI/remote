import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

/// WebSocket connection status indicator
class WebSocketIndicator extends StatelessWidget {
  final bool isConnected;
  final String? label;
  final bool showLabel;

  const WebSocketIndicator({
    Key? key,
    required this.isConnected,
    this.label,
    this.showLabel = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = isConnected ? AppColors.connected : AppColors.disconnected;
    final statusLabel = label ?? (isConnected ? 'Connecté' : 'Déconnecté');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              if (isConnected)
                BoxShadow(
                  color: color.withOpacity(0.5),
                  blurRadius: 6,
                  spreadRadius: 2,
                ),
            ],
          ),
        ),
        if (showLabel) ...[
          SizedBox(width: AppSizes.spaceS),
          Text(
            statusLabel,
            style: TextStyle(
              color: color,
              fontSize: AppSizes.fontM,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
