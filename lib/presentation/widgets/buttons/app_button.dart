import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum ButtonVariant { primary, secondary, outline, ghost, destructive }
enum ButtonSize { sm, md, lg }

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final ButtonSize size;
  final bool isLoading;
  final Widget? icon;
  final bool fullWidth;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.primary,
    this.size = ButtonSize.md,
    this.isLoading = false,
    this.icon,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final double height = switch (size) {
      ButtonSize.sm => 36,
      ButtonSize.md => 44,
      ButtonSize.lg => 52,
    };

    final double fontSize = switch (size) {
      ButtonSize.sm => 13,
      ButtonSize.md => 14,
      ButtonSize.lg => 16,
    };

    final double iconSize = switch (size) {
      ButtonSize.sm => 16,
      ButtonSize.md => 18,
      ButtonSize.lg => 20,
    };

    Widget buttonChild = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == ButtonVariant.primary || variant == ButtonVariant.destructive
                    ? Colors.white
                    : AppTheme.foreground,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                SizedBox(width: iconSize, height: iconSize, child: icon),
                const SizedBox(width: 8),
              ],
              Text(
                text,
                style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w600),
              ),
            ],
          );

    Widget button = switch (variant) {
      ButtonVariant.primary => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          foregroundColor: Colors.white,
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
        ),
        child: buttonChild,
      ),
      ButtonVariant.secondary => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.muted,
          foregroundColor: AppTheme.foreground,
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
        ),
        child: buttonChild,
      ),
      ButtonVariant.outline => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
        ),
        child: buttonChild,
      ),
      ButtonVariant.ghost => TextButton(
        onPressed: isLoading ? null : onPressed,
        style: TextButton.styleFrom(
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
        ),
        child: buttonChild,
      ),
      ButtonVariant.destructive => ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.destructive,
          foregroundColor: Colors.white,
          minimumSize: Size(fullWidth ? double.infinity : 0, height),
        ),
        child: buttonChild,
      ),
    };

    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}
