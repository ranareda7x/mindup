import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF7353A6);
  static const Color deep = Color(0xFF493477);
  static const Color lavender = Color(0xFFA58ACB);
  static const Color lightLavender = Color(0xFFE8DFF4);
  static const Color background = Color(0xFFF7F4FB);
  static const Color white = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF302544);
  static const Color textSecondary = Color(0xFF8B8299);

  /// Muted berry used only for validation errors / failed states so they stay
  /// distinguishable while remaining inside the purple family.
  static const Color error = Color(0xFFB5386A);

  static const LinearGradient gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, deep],
  );

  static const LinearGradient softGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [lightLavender, background],
  );

  static final List<BoxShadow> softShadow = [
    BoxShadow(
      color: primary.withValues(alpha: 0.12),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}
