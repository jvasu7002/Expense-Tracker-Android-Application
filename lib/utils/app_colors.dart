import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand / Primary palette (Dark Navy & Blue)
  static const Color primary = Color(0xFF1B365D);
  static const Color primaryLight = Color(0xFF2B548C);
  static const Color primaryDark = Color(0xFF102340);
  static const Color accent = Color(0xFF2563EB);

  // Neutral surfaces
  static const Color background = Color(0xFFF5F7FA);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFEEF2F6);
  static const Color border = Color(0xFFE2E8F0);

  // Typography
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);

  // Semantic colors
  static const Color success = Color(0xFF15803D);
  static const Color successLight = Color(0xFFDCFCE7);
  static const Color error = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706);

  // Category colors
  static const Map<String, Color> categoryColors = {
    'Food': Color(0xFFEA580C),
    'Travel': Color(0xFF0284C7),
    'Shopping': Color(0xFF9333EA),
    'Bills': Color(0xFFDC2626),
    'Entertainment': Color(0xFFDB2777),
    'Health': Color(0xFF059669),
    'Education': Color(0xFF2563EB),
    'Other': Color(0xFF475569),
  };

  static Color getCategoryColor(String category) {
    return categoryColors[category] ?? primary;
  }
}
