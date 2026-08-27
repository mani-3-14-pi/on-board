import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.icon,
    this.height = 56.0,
    this.gradient,
    this.backgroundColor,
    this.textColor = Colors.white,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final double height;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final effectiveGradient = onPressed == null || isLoading
        ? null
        : (gradient ?? AppColors.primaryGradient);

    final disabledColor = AppColors.border;

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        color: effectiveGradient == null
            ? (onPressed == null || isLoading
                  ? disabledColor
                  : (backgroundColor ?? AppColors.primary))
            : null,
        borderRadius: BorderRadius.circular(16),
        boxShadow: onPressed == null || isLoading
            ? null
            : [
                BoxShadow(
                  color: (backgroundColor ?? AppColors.primary).withValues(
                    alpha: 0.35,
                  ),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                  spreadRadius: -2,
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isLoading ? null : onPressed,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: isLoading
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      key: const ValueKey('content'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            color: onPressed == null
                                ? AppColors.lightInk
                                : textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                          ),
                        ),
                        if (icon != null) ...[
                          const SizedBox(width: 8),
                          Icon(
                            icon,
                            size: 19,
                            color: onPressed == null
                                ? AppColors.lightInk
                                : textColor,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
