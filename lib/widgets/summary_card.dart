import 'package:flutter/material.dart';

import '../utils/app_colors.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String? subtitle;
  final IconData icon;
  final Color iconColor;
  final bool isPrimary;

  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.subtitle,
    required this.icon,
    this.iconColor = AppColors.primary,
    this.isPrimary = false,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isPrimary ? AppColors.primary : AppColors.surface;
    final titleColor =
        isPrimary ? Colors.white.withOpacity(0.85) : AppColors.textSecondary;
    final valueColor = isPrimary ? Colors.white : AppColors.textPrimary;
    final subtitleColor =
        isPrimary ? Colors.white.withOpacity(0.75) : AppColors.textMuted;
    final iconBgColor = isPrimary
        ? Colors.white.withOpacity(0.16)
        : iconColor.withOpacity(0.12);
    final resolvedIconColor = isPrimary ? Colors.white : iconColor;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isPrimary ? 20 : 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: isPrimary ? null : Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: isPrimary
                ? AppColors.primary.withOpacity(0.22)
                : Colors.black.withOpacity(0.04),
            blurRadius: isPrimary ? 16 : 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: isPrimary ? 22 : 18,
                  color: resolvedIconColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isPrimary ? 14 : 13,
                    fontWeight: FontWeight.w500,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: isPrimary ? 16 : 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontSize: isPrimary ? 30 : 20,
                fontWeight: FontWeight.w700,
                color: valueColor,
                letterSpacing: -0.5,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: subtitleColor,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
