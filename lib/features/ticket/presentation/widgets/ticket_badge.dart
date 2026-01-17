import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';

class StatusBadge extends StatelessWidget {
  final String text;
  final Color color;
  final Color? textColor;

  const StatusBadge({
    super.key,
    required this.text,
    required this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingMedium,
        vertical: Sizes.paddingSmall * 0.8,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
        border: Border.all(
          color: color.withValues(alpha: 0.4),
          width: 1.w,
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: Sizes.fontSizeBody,
          fontWeight: FontWeight.w600,
          color: textColor ?? color,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Helper class to create pre-configured status badges
/// Usage: TicketBadges.open(), TicketBadges.high(), etc.
class TicketBadges {
  // ==================== STATUS BADGES ====================
  
  /// Blue "Open" status badge
  static Widget open() => const StatusBadge(
        text: 'Open',
        color: AppColors.statusOpen,
        textColor: AppColors.textPrimary,
      );

  /// Yellow "In Progress" status badge
  static Widget inProgress() => const StatusBadge(
        text: 'In Progress',
        color: AppColors.statusInProgress,
        textColor: AppColors.textPrimary,
      );

  /// Green "Closed" status badge
  static Widget closed() => const StatusBadge(
        text: 'Closed',
        color: AppColors.statusClosed,
        textColor: AppColors.textPrimary,
      );

  // ==================== PRIORITY BADGES ====================
  
  /// Red "High" priority badge
  static Widget high() => const StatusBadge(
        text: 'High',
        color: AppColors.error,
        textColor: AppColors.textPrimary,
      );

  /// Lime green "Medium" priority badge
  static Widget medium() => const StatusBadge(
        text: 'Medium',
        color: AppColors.priorityMedium,
        textColor: AppColors.textPrimary,
      );

  /// Gray "Low" priority badge
  static Widget low() => const StatusBadge(
        text: 'Low',
        color: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
      );

  // ==================== CATEGORY BADGES ====================
  
  /// Blue "Technical" category badge
  static Widget technical() => const StatusBadge(
        text: 'Technical',
        color: AppColors.categoryTechnical,
        textColor: AppColors.textPrimary,
      );

  /// Gray "Support" category badge
  static Widget support() => const StatusBadge(
        text: 'Support',
        color: AppColors.textSecondary,
        textColor: AppColors.textPrimary,
      );

  // ==================== CUSTOM BADGE ====================
  
  /// Create a custom badge with any text and color
  static Widget custom({
    required String text,
    required Color color,
    Color? textColor,
  }) =>
      StatusBadge(
        text: text,
        color: color,
        textColor: textColor,
      );
}
