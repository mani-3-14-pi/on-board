import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({
    this.size = 52.0,
    this.showText = true,
    this.fontSize = 24.0,
    this.isLight = false,
    super.key,
  });

  final double size;
  final bool showText;
  final double fontSize;
  final bool isLight;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.restaurant_rounded,
              color: Colors.white.withValues(alpha: 0.9),
              size: size * 0.52,
            ),
            Positioned(
              right: size * 0.15,
              top: size * 0.15,
              child: Container(
                width: size * 0.18,
                height: size * 0.18,
                decoration: const BoxDecoration(
                  color: AppColors.amber,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!showText) {
      return iconWidget;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        iconWidget,
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Meal',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w900,
                      color: isLight ? Colors.white : AppColors.ink,
                      letterSpacing: -0.8,
                    ),
                  ),
                  TextSpan(
                    text: 'Mate',
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                      letterSpacing: -0.8,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'CRAVINGS DELIVERED',
              style: TextStyle(
                fontSize: fontSize * 0.36,
                fontWeight: FontWeight.w800,
                color: isLight
                    ? Colors.white.withValues(alpha: 0.7)
                    : AppColors.mutedInk,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
