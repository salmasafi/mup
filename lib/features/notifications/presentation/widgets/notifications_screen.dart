import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';
import 'notification_item.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  static const String routeName = '/notifications';

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<NotificationsCubit>().loadMore();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Gradient background matching TicketsScreen
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E7490), Color(0xFF0891A8), Color(0xFF06B6D4)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom App Bar
              Container(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                child: Row(
                  children: [
                    // Circular Back Button
                    InkWell(
                      onTap: () => context.pop(),
                      child: Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                      ),
                    ),
                    SizedBox(width: 16.w),

                    // Bell Icon and Title
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.notifications_none_outlined,
                              color: Colors.white,
                              size: 24.sp,
                            ),
                            SizedBox(width: 12.w),
                            Text(
                              'Notifications',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 22.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                        BlocBuilder<NotificationsCubit, NotificationsState>(
                          builder: (context, state) {
                            final count = state is NotificationsLoaded
                                ? state.unreadCount
                                : 0;
                            return Padding(
                              padding: EdgeInsets.only(left: 36.w),
                              child: Text(
                                '$count unread',
                                style: TextStyle(
                                  color: AppColors.textSecondary.withOpacity(
                                    0.8,
                                  ),
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const Spacer(),

                    // Mark all as read button
                    BlocBuilder<NotificationsCubit, NotificationsState>(
                      builder: (context, state) {
                        final count = state is NotificationsLoaded
                            ? state.unreadCount
                            : 0;
                        if (count == 0) return const SizedBox.shrink();

                        return InkWell(
                          onTap: () => context
                              .read<NotificationsCubit>()
                              .markAllAsRead(),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check,
                                  color: Colors.white70,
                                  size: 16.sp,
                                ),
                                SizedBox(width: 8.w),
                                Text(
                                  'Mark all as read',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Main Content
              Expanded(
                child: BlocBuilder<NotificationsCubit, NotificationsState>(
                  builder: (context, state) {
                    if (state is NotificationsInitial ||
                        (state is NotificationsLoading &&
                            state is! NotificationsLoaded)) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    if (state is NotificationsError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 48,
                              color: Colors.white70,
                            ),
                            SizedBox(height: 16.h),
                            Text(
                              state.message,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                              ),
                            ),
                            SizedBox(height: 16.h),
                            ElevatedButton(
                              onPressed: () => context
                                  .read<NotificationsCubit>()
                                  .loadNotifications(refresh: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.primary,
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );
                    }

                    if (state is NotificationsLoaded) {
                      return _buildMainContent(state);
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainContent(NotificationsLoaded state) {
    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 0, 20.w, 20.h),
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
      decoration: BoxDecoration(
        color: AppColors.cardBackground, // Dark Teal for content area
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: AppColors.textPrimary.withOpacity(0.1),
          width: 1.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'All Notifications',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Your notifications from the past 7 days',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary.withOpacity(0.8),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),

          // Notifications List or Empty State
          if (state.notifications.isEmpty)
            _buildEmptyState()
          else
            _buildNotificationsList(state),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.notifications_off_outlined,
                size: 60.sp,
                color: Colors.white24,
              ),
            ),
            SizedBox(height: 20.h),
            Text(
              'No notifications',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "You're all caught up!",
              style: TextStyle(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsList(NotificationsLoaded state) {
    return Expanded(
      child: RefreshIndicator(
        onRefresh: () =>
            context.read<NotificationsCubit>().loadNotifications(refresh: true),
        child: ListView.separated(
          controller: _scrollController,
          itemCount:
              state.notifications.length +
              (state.hasMore ? 1 : 1), // Always 1 extra for indicator
          separatorBuilder: (context, index) =>
              Divider(height: 1, color: AppColors.textPrimary.withOpacity(0.1)),
          itemBuilder: (context, index) {
            if (index >= state.notifications.length) {
              if (state.hasMore) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              return _buildEndIndicator();
            }

            final notification = state.notifications[index];
            return NotificationItem(
              notification: notification,
              onTap: () {
                context.read<NotificationsCubit>().markAsRead(notification.id);

                // Navigation Logic based on Type
                final data = notification.data;
                if (data != null) {
                  switch (notification.type) {
                    case 'ticket_assigned':
                    case 'ticket_updated':
                    case 'ticket_commented':
                      if (data['ticketId'] != null) {
                        context.push('/tickets');
                      }
                      break;
                  }
                }
              },
              onDismiss: () {
                if (!notification.isRead) {
                  context.read<NotificationsCubit>().markAsRead(
                    notification.id,
                  );
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildEndIndicator() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 24.h),
      child: Column(
        children: [
          Divider(color: AppColors.textPrimary.withOpacity(0.1), height: 1),
          SizedBox(height: 24.h),
          Text(
            "You've reached the end",
            style: TextStyle(
              color: AppColors.textSecondary.withOpacity(0.8),
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
