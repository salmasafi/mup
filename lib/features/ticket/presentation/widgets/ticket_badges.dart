import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';

class TicketBadges {
  static Widget open() {
    return _buildBadge(
      label: 'Open',
      color: AppColors.statusOpen,
      icon: Icons.info_outline,
    );
  }

  static Widget inProgress() {
    return _buildBadge(
      label: 'In Progress',
      color: AppColors.statusInProgress,
      icon: Icons.access_time,
    );
  }

  static Widget closed() {
    return _buildBadge(
      label: 'Closed',
      color: AppColors.statusClosed,
      icon: Icons.check_circle_outline,
    );
  }

  static Widget high() {
    return _buildBadge(
      label: 'High',
      color: AppColors.error,
      icon: Icons.priority_high,
    );
  }

  static Widget medium() {
    return _buildBadge(
      label: 'Medium',
      color: AppColors.priorityMedium,
      icon: Icons.remove,
    );
  }

  static Widget low() {
    return _buildBadge(
      label: 'Low',
      color: AppColors.categoryTechnical,
      icon: Icons.arrow_downward,
    );
  }

  static Widget technical() {
    return _buildBadge(
      label: 'Technical',
      color: AppColors.categoryTechnical,
      icon: Icons.computer,
    );
  }

  static Widget support() {
    return _buildBadge(
      label: 'Support',
      color: AppColors.primaryLight,
      icon: Icons.headset_mic,
    );
  }

  static Widget _buildBadge({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 6.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
