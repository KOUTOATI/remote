import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../data/models/command_models.dart';

/// Command button widget for remote control
class CommandButton extends StatefulWidget {
  final AvailableCommand command;
  final VoidCallback onPressed;
  final bool isLoading;
  final bool isEnabled;
  final double size;
  final IconData? customIcon;
  final String? customLabel;

  const CommandButton({
    Key? key,
    required this.command,
    required this.onPressed,
    this.isLoading = false,
    this.isEnabled = true,
    this.size = 56,
    this.customIcon,
    this.customLabel,
  }) : super(key: key);

  @override
  State<CommandButton> createState() => _CommandButtonState();
}

class _CommandButtonState extends State<CommandButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.isEnabled && !widget.isLoading
          ? (_) {
              setState(() => _isPressed = true);
              widget.onPressed();
            }
          : null,
      onTapUp: widget.isEnabled && !widget.isLoading
          ? (_) {
              setState(() => _isPressed = false);
            }
          : null,
      onTapCancel: () {
        setState(() => _isPressed = false);
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          color: _getButtonColor(),
          shape: BoxShape.circle,
          boxShadow: [
            if (!_isPressed && widget.isEnabled)
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 2,
              ),
          ],
        ),
        child: widget.isLoading
            ? const Padding(
                padding: EdgeInsets.all(AppSizes.paddingM),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _getIcon(),
                    color: AppColors.white,
                    size: AppSizes.iconL,
                  ),
                  if (widget.customLabel != null) ...[
                    SizedBox(height: AppSizes.spaceXS),
                    Text(
                      widget.customLabel!,
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: AppSizes.fontS,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Color _getButtonColor() {
    if (!widget.isEnabled) {
      return AppColors.greyLight;
    }
    if (_isPressed) {
      return AppColors.primaryDark;
    }
    return AppColors.primary;
  }

  IconData _getIcon() {
    if (widget.customIcon != null) {
      return widget.customIcon!;
    }

    switch (widget.command) {
      case AvailableCommand.up:
        return Icons.arrow_upward;
      case AvailableCommand.down:
        return Icons.arrow_downward;
      case AvailableCommand.left:
        return Icons.arrow_back;
      case AvailableCommand.right:
        return Icons.arrow_forward;
      case AvailableCommand.enter:
        return Icons.check_circle;
      case AvailableCommand.mute:
        return Icons.volume_off;
      case AvailableCommand.volumeUp:
        return Icons.volume_up;
      case AvailableCommand.volumeDown:
        return Icons.volume_down;
      case AvailableCommand.copy:
        return Icons.copy;
      case AvailableCommand.paste:
        return Icons.assignment;
      case AvailableCommand.selectAll:
        return Icons.select_all;
      case AvailableCommand.altTab:
        return Icons.apps;
      case AvailableCommand.startPresentation:
        return Icons.slideshow;
      case AvailableCommand.endPresentation:
        return Icons.close;
    }
  }
}
