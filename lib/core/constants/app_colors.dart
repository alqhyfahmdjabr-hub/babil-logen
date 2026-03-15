import 'package:flutter/material.dart';

/// ألوان التطبيق - مستوحاة من الذهب والفخامة
class AppColors {
  AppColors._();

  // الألوان الأساسية
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFF5E6A3);
  static const Color goldDark = Color(0xFFB8960C);
  static const Color goldShimmer = Color(0xFFFFD700);

  // الخلفيات
  static const Color backgroundDark = Color(0xFF0D0D0D);
  static const Color backgroundCard = Color(0xFF1A1A1A);
  static const Color backgroundElevated = Color(0xFF252525);
  static const Color surfaceDark = Color(0xFF2C2C2C);

  // النصوص
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textGold = Color(0xFFD4AF37);
  static const Color textMuted = Color(0xFF707070);

  // الحالات
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);

  // التدرجات
  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldDark, gold, goldLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [backgroundDark, Color(0xFF1A1A2E)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [backgroundCard, Color(0xFF1E1E2E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
