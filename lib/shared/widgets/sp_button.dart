import 'package:flutter/material.dart';
import 'package:scholarpath/core/constants/app_colors.dart';

enum SPButtonVariant { primary, secondary, outlined, ghost }

class SPButton extends StatelessWidget {
  const SPButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = SPButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final SPButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget child = isLoading
        ? SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: variant == SPButtonVariant.primary
                  ? AppColors.tealDark
                  : AppColors.teal,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 20),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: switch (variant) {
                    SPButtonVariant.primary => AppColors.tealDark,
                    SPButtonVariant.secondary => AppColors.tealDark,
                    SPButtonVariant.outlined => AppColors.teal,
                    SPButtonVariant.ghost => AppColors.teal,
                  },
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          );

    final minSize = fullWidth
        ? const Size(double.infinity, 54)
        : const Size(0, 54);

    return switch (variant) {
      SPButtonVariant.primary || SPButtonVariant.secondary => ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.teal,
            foregroundColor: AppColors.tealDark,
            disabledBackgroundColor: AppColors.teal.withValues(alpha: 0.4),
            elevation: 0,
            minimumSize: minSize,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: child,
        ),
      SPButtonVariant.outlined => OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.teal,
            side: const BorderSide(color: AppColors.border),
            minimumSize: minSize,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: child,
        ),
      SPButtonVariant.ghost => TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(minimumSize: minSize),
          child: child,
        ),
    };
  }
}
