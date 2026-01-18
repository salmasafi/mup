import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/colors.dart';

class TicketCard extends StatelessWidget {
  final String id;
  final String title;
  final Widget status;
  final Widget priority;
  final Widget category;
  final String createdBy;
  final String assignedTo;
  final String date;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TicketCard({
    super.key,
    required this.id,
    required this.title,
    required this.status,
    required this.priority,
    required this.category,
    required this.createdBy,
    required this.assignedTo,
    required this.date,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onView,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h),
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.textPrimary.withOpacity(0.1),
              width: 0.5.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4.r,
                offset: Offset(0, 2.h),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: ID + Badges + Actions
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        id,
                        style: TextStyle(
                          fontSize: 15.sp, // Increased from 14
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryLight,
                          letterSpacing: 0.5,
                        ),
                      ),
                      _buildActionRow(),
                    ],
                  ),
                  SizedBox(width: 8.w),
                  Row(
                    children: [
                      _buildMiniBadge(status),
                      SizedBox(width: 6.w),
                      _buildMiniBadge(priority),
                      SizedBox(width: 6.w),
                      _buildMiniBadge(category),
                    ],
                  ),
                ],
              ),

              SizedBox(height: 12.h),

              // Title
              Text(
                title,
                style: TextStyle(
                  fontSize: 18.sp, // Increased from 16
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  height: 1.3,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              SizedBox(height: 12.h),
              Divider(
                height: 1,
                color: AppColors.textPrimary.withValues(alpha: 0.1),
              ),
              SizedBox(height: 10.h),

              // Footer Info (Responsive Grid)
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 300) {
                    // Wide layout - side by side
                    return Row(
                      children: [
                        Expanded(
                          child: _buildCompactInfo(Icons.person, createdBy),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: _buildCompactInfo(Icons.calendar_today, date),
                        ),
                      ],
                    );
                  } else {
                    // Narrow layout - stacked
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildCompactInfo(Icons.person, createdBy),
                        SizedBox(height: 6.h),
                        _buildCompactInfo(Icons.calendar_today, date),
                      ],
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniBadge(Widget badge) {
    return Transform.scale(scale: 0.95, child: badge); // Slightly larger scale
  }

  Widget _buildCompactInfo(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          size: 17.sp, // Increased from 16.sp
          color: AppColors.textSecondary.withValues(alpha: 0.8),
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 15.sp, // Increased from 13.sp
              color: AppColors.textPrimary.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildActionRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIconAction(
          Icons.remove_red_eye_outlined,
          onView,
          AppColors.primaryLight,
        ),
        SizedBox(width: 6.w),
        _buildIconAction(Icons.edit_outlined, onEdit, Colors.orange),
        SizedBox(width: 6.w),
        _buildIconAction(Icons.delete_outline, onDelete, Colors.red),
      ],
    );
  }

  Widget _buildIconAction(IconData icon, VoidCallback onTap, Color color) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Container(
          padding: EdgeInsets.all(8.w),
          child: Icon(icon, size: 18.sp, color: color.withOpacity(0.8)),
        ),
      ),
    );
  }
}
