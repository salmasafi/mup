import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/notification_entity.dart';
import '../../constants/notification_types.dart';
import '../../../../core/constants/colors.dart';
import 'package:timeago/timeago.dart' as timeago;

class NotificationItem extends StatelessWidget {
  final NotificationEntity notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const NotificationItem({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.2),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(Icons.delete_outline, color: AppColors.error, size: 24.sp),
      ),
      onDismissed: (_) => onDismiss(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8.r),
          hoverColor: Colors.white.withOpacity(0.05),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 0.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Purple Dot for Unread (Strict Website Style)
                Container(
                  margin: EdgeInsets.only(top: 8.h, right: 16.w),
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: notification.isRead
                        ? Colors.transparent
                        : const Color(
                            0xFFA855F7,
                          ), // Amethyst purple as seen in website
                    shape: BoxShape.circle,
                  ),
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              margin: EdgeInsets.only(left: 8.w),
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: AppColors.primaryLight.withOpacity(
                                    0.3,
                                  ),
                                ),
                              ),
                              child: Text(
                                'New',
                                style: TextStyle(
                                  color: AppColors.primaryLight,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        notification.message,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AppColors.textSecondary.withOpacity(0.9),
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Text(
                            _getJustNow(notification.createdAt),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 12.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.12),
                              ),
                            ),
                            child: Text(
                              _getTypeLabel(notification.type),
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getJustNow(int timestamp) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = now - timestamp;
    if (diff < 60000) return 'Just now';
    return timeago.format(DateTime.fromMillisecondsSinceEpoch(timestamp));
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case NotificationTypes.ticketAssigned:
        return 'ticket assigned';
      case NotificationTypes.ticketUpdated:
        return 'ticket updated';
      case NotificationTypes.ticketCommented:
        return 'comment added';
      case NotificationTypes.orderCreated:
        return 'order created';
      default:
        return type.replaceAll('_', ' ');
    }
  }
}
