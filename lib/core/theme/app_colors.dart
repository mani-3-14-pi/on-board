import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand & Accent Colors
  static const primary = Color(0xFFFF4E27);
  static const primaryDark = Color(0xFFE53912);
  static const primaryLight = Color(0xFFFF7A59);
  static const primarySoft = Color(0xFFFFF0EC);
  static const secondary = Color(0xFF1E293B);

  // Neutral Colors
  static const ink = Color(0xFF0F172A);
  static const inkSecondary = Color(0xFF334155);
  static const mutedInk = Color(0xFF64748B);
  static const lightInk = Color(0xFF94A3B8);
  static const background = Color(0xFFFAFAF9);
  static const surface = Colors.white;
  static const border = Color(0xFFE2E8F0);
  static const borderLight = Color(0xFFF1F5F9);

  // Semantic Status Colors
  static const success = Color(0xFF10B981);
  static const successSoft = Color(0xFFECFDF5);
  static const warning = Color(0xFFF59E0B);
  static const warningSoft = Color(0xFFFFFBEB);
  static const error = Color(0xFFEF4444);
  static const errorSoft = Color(0xFFFEF2F2);
  static const info = Color(0xFF3B82F6);
  static const infoSoft = Color(0xFFEFF6FF);

  // Decorative Food Pastel Accents
  static const peach = Color(0xFFFFEDD5);
  static const amber = Color(0xFFFEF3C7);
  static const mint = Color(0xFFD1FAE5);
  static const sky = Color(0xFFE0F2FE);
  static const lavender = Color(0xFFEDE9FE);
  static const rose = Color(0xFFFFE4E6);

  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFFFF5222), Color(0xFFFF7A45)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const heroGradient = LinearGradient(
    colors: [Color(0xFFFFF7F4), Color(0xFFFFF1EB), Color(0xFFFAFAF9)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const cardGradient = LinearGradient(
    colors: [Colors.white, Color(0xFFFAFAF9)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
