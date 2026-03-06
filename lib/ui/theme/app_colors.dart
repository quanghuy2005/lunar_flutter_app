import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color gold = Color(0xFFF4C025);
  static const Color goldLight = Color(0xFFFAD96A);
  static const Color goldDark = Color(0xFFD4A012);

  static const Color navyDark = Color(0xFF0A0E27);
  static const Color navyMedium = Color(0xFF141836);
  static const Color navyLight = Color(0xFF1E2348);
  static const Color navySurface = Color(0xFF252A50);

  static const Color categoryWork = Color(0xFF4A90D9);
  static const Color categoryFamily = Color(0xFFE87FA0);
  static const Color categoryHealth = Color(0xFF4CAF50);
  static const Color categorySpiritual = Color(0xFFF4C025);
  static const Color categoryOther = Color(0xFF9E9E9E);

  static const Color priorityLow = Color(0xFF4CAF50);
  static const Color priorityMedium = Color(0xFFFF9800);
  static const Color priorityHigh = Color(0xFFE53935);

  static const Color textPrimary = Color(0xFFE8E8F0);
  static const Color textSecondary = Color(0xFF9DA3C0);
  static const Color textMuted = Color(0xFF6B7094);

  static const Color lightSurface = Color(0xFFF5F5FA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF5A5A7A);

  static Color getCategoryColor(String category) {
    switch (category) {
      case 'Công việc':
        return categoryWork;
      case 'Gia đình':
        return categoryFamily;
      case 'Sức khỏe':
        return categoryHealth;
      case 'Tâm linh':
        return categorySpiritual;
      default:
        return categoryOther;
    }
  }

  static Color getPriorityColor(int priority) {
    switch (priority) {
      case 0:
        return priorityLow;
      case 1:
        return priorityMedium;
      case 2:
        return priorityHigh;
      default:
        return priorityMedium;
    }
  }
}
