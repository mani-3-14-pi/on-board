import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StateMessageType { error, warning, success, info }

class StateMessage extends StatelessWidget {
  const StateMessage({
    required this.message,
    this.type = StateMessageType.error,
    this.onDismiss,
    super.key,
  });

  final String message;
  final StateMessageType type;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (message.isEmpty) return const SizedBox.shrink();

    final (Color bg, Color border, Color text, IconData icon) = switch (type) {
      StateMessageType.error => (
        AppColors.peach.withValues(alpha: 0.5),
        AppColors.error.withValues(alpha: 0.3),
        AppColors.error,
        Icons.error_outline_rounded,
      ),
      StateMessageType.warning => (
        AppColors.peach,
        AppColors.warning.withValues(alpha: 0.3),
        AppColors.warning,
        Icons.warning_amber_rounded,
      ),
      StateMessageType.success => (
        AppColors.mint,
        AppColors.success.withValues(alpha: 0.3),
        AppColors.success,
        Icons.check_circle_outline_rounded,
      ),
      StateMessageType.info => (
        AppColors.sky,
        AppColors.primary.withValues(alpha: 0.3),
        AppColors.ink,
        Icons.info_outline_rounded,
      ),
    };

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: text),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: text,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (onDismiss != null)
            GestureDetector(
              onTap: onDismiss,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xs),
                child: Icon(Icons.close_rounded, size: 18, color: text),
              ),
            ),
        ],
      ),
    );
  }
}
