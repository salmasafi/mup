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
            padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIcon(notification.type),
                SizedBox(width: 14.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontWeight: notification.isRead
                                    ? FontWeight.w500
                                    : FontWeight.w700,
                                fontSize: 14.sp,
                                color: notification.isRead
                                    ? AppColors.textPrimary.withOpacity(0.9)
                                    : AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              margin: EdgeInsets.only(left: 8.w, top: 2.h),
                              width: 8.w,
                              height: 8.w,
                              decoration: const BoxDecoration(
                                color: AppColors.priorityMedium,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        notification.message,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      SizedBox(height: 6.h),
                      Text(
                        timeago.format(
                          DateTime.fromMillisecondsSinceEpoch(
                            notification.createdAt,
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: AppColors.textSecondary.withOpacity(0.6),
                        ),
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

  Widget _buildIcon(String type) {
    IconData iconData;
    Color color;

    switch (type) {
      case NotificationTypes.ticketAssigned:
      case NotificationTypes.ticketUpdated:
      case NotificationTypes.ticketCommented:
        iconData = Icons.confirmation_number_outlined;
        color = AppColors.statusInProgress;
        break;
      case NotificationTypes.orderCreated:
      case NotificationTypes.orderUpdated:
      case NotificationTypes.orderApproved:
      case NotificationTypes.orderRejected:
        iconData = Icons.shopping_cart_outlined;
        color = AppColors.statusClosed;
        break;
      case NotificationTypes.systemAlert:
        iconData = Icons.warning_amber_rounded;
        color = AppColors.error;
        break;
      case NotificationTypes.documentUploaded:
      case NotificationTypes.documentShared:
        iconData = Icons.description_outlined;
        color = AppColors.primaryLight;
        break;
      default:
        iconData = Icons.notifications_none_outlined;
        color = AppColors.textSecondary;
    }

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color.withOpacity(0.3), width: 1.w),
      ),
      child: Icon(iconData, color: color, size: 20.sp),
    );
  }
}
