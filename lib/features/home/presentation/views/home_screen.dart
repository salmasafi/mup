// ignore_for_file: unused_local_variable

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';
import '../../../../core/widgets/custom_search_bar.dart';
import '../../../ticket/presentation/view/tickets_screen.dart';
import '../widgets/portal_card.dart';
import '../../../../core/services/api_service.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../notifications/presentation/cubit/notifications_state.dart';
import '../../../notifications/presentation/widgets/notification_badge.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static String routeName = '/home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ApiService.currentUserId != null && ApiService.currentAppId != null) {
        context.read<NotificationsCubit>().initialize(
          userId: ApiService.currentUserId!,
          appId: ApiService.currentAppId!,
        );
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(
          0xFF0E7490,
        ), // AppColors.primary.withValues(alpha: 0.6),
        title: Row(
          children: [
            _buildAvatar(50.w, 50.h, 25.w),
            SizedBox(width: Sizes.paddingMedium),

            Expanded(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Welcome, ',
                                style: TextStyle(
                                  fontSize: Sizes.fontSizeSubtitle * 1.1,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 0.3,
                                  height: 1.1,
                                ),
                              ),
                              Text(
                                'Owner User',
                                style: TextStyle(
                                  fontSize: Sizes.fontSizeSubtitle * 1.1,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 0.3,
                                  height: 1.1,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'owner@example.com',
                            style: TextStyle(
                              fontSize: Sizes.fontSizeBody,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textSecondary.withValues(
                                alpha: 0.9,
                              ),
                              letterSpacing: 0.2,
                            ),
                          ),
                        ],
                      ),

                      // Notification Badge
                      _buildNotificationBadge(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              // Color(0xFF0E4A5C), // Darker teal-blue
              Color(0xFF0E7490), // Primary
              Color(0xFF06B6D4), // Primary light
              // AppColors.primary.withValues(alpha: 0.7),
              // AppColors.primaryLight.withValues(alpha: 0.05),
            ],
            // stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Sizes.paddingLarge * 1.5,
                    ),
                    child: _buildPortalGrid(constraints.maxWidth),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingLarge * 1.5,
        vertical: Sizes.paddingLarge,
      ),

      // decoration: BoxDecoration(
      //   color: Colors.black.withValues(alpha: 0.15),
      //   border: Border(
      //     bottom: BorderSide(
      //       color: AppColors.textPrimary.withValues(alpha: 0.1),
      //       width: 1.w,
      //     ),
      //   ),
      //   boxShadow: [
      //     BoxShadow(
      //       color: Colors.black.withValues(alpha: 0.1),
      //       blurRadius: 10.r,
      //       offset: Offset(0, 2.h),
      //     ),
      //   ],
      // ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row(
          //   children: [
          //     _buildAvatar(50.w, 50.h, 25.w),
          //     SizedBox(width: Sizes.paddingMedium),
          //     Expanded(
          //       child: Column(
          //         children: [
          //           Row(
          //             crossAxisAlignment: CrossAxisAlignment.start,
          //             children: [
          //               Text(
          //                 'Welcome, ',
          //                 style: TextStyle(
          //                   fontSize: Sizes.fontSizeSubtitle * 1.1,
          //                   fontWeight: FontWeight.w600,
          //                   color: AppColors.textPrimary,
          //                   letterSpacing: 0.3,
          //                   height: 1.1,
          //                 ),
          //               ),
          //               Text(
          //                 'Owner User',
          //                 style: TextStyle(
          //                   fontSize: Sizes.fontSizeSubtitle * 1.1,
          //                   fontWeight: FontWeight.w700,
          //                   color: AppColors.textPrimary,
          //                   letterSpacing: 0.3,
          //                   height: 1.1,
          //                 ),
          //               ),
          //             ],
          //           ),
          //           Row(
          //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //             children: [
          //               Text(
          //                 'owner@example.com',
          //                 style: TextStyle(
          //                   fontSize: Sizes.fontSizeBody,
          //                   fontWeight: FontWeight.w400,
          //                   color: AppColors.textSecondary.withValues(alpha: 0.9),
          //                   letterSpacing: 0.2,
          //                 ),
          //               ),
          //               // SizedBox(width: Sizes.sectionSpacing),
          //               Text(
          //                 'Demo App',
          //                 style: TextStyle(
          //                   fontSize: Sizes.fontSizeBody,
          //                   fontWeight: FontWeight.w400,
          //                   color: AppColors.textSecondary.withValues(alpha: 0.85),
          //                   letterSpacing: 0.2,
          //                 ),
          //               ),
          //               //    SizedBox(width: Sizes.sectionSpacing),
          //               Text(
          //                 '@demo',
          //                 style: TextStyle(
          //                   fontSize: Sizes.fontSizeBody,
          //                   fontWeight: FontWeight.w400,
          //                   color: AppColors.textSecondary.withValues(alpha: 0.85),
          //                   letterSpacing: 0.2,
          //                 ),
          //               ),
          //             ],
          //           ),
          //         ],
          //       ),
          //     ),
          //   ],
          // ),
          // SizedBox(height: Sizes.paddingMedium),
          SizedBox(
            width: double.infinity,
            child: CustomSearchBar(
              controller: _searchController,
              hintText: 'Search portal...',
              onChanged: (value) {
                log('Search: $value');
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(double width, double height, double iconSize) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingSmall * 1.2),
      // width: width,
      //height: height,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.textPrimary.withValues(alpha: 0.3),
          width: 2.w,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8.r,
            offset: Offset(0, 1.h),
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.4),
            blurRadius: 8.r,
            spreadRadius: -2.r,
          ),
        ],
      ),
      child: Icon(
        Icons.person_outline,
        size: iconSize,
        color: AppColors.textPrimary,
      ),
    );
  }

  Widget _buildPortalGrid(double maxWidth) {
    int crossAxisCount = 1;
    double aspectRatio = 2.2;
    double spacing = Sizes.paddingMedium;

    if (maxWidth > 1400) {
      crossAxisCount = 4;
      aspectRatio = 3.8;
      spacing = Sizes.paddingMedium * 1.2;
    } else if (maxWidth > 1000) {
      crossAxisCount = 3;
      aspectRatio = 3.5;
      spacing = Sizes.paddingMedium * 1.1;
    } else if (maxWidth > 700) {
      crossAxisCount = 2;
      aspectRatio = 3.0;
    } else if (maxWidth > 500) {
      crossAxisCount = 2;
      aspectRatio = 2.5;
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      childAspectRatio: 1,
      children: [
        PortalCard(
          icon: Icons.inventory_2_outlined,
          title: 'Order history',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Order history tapped'),
        ),
        PortalCard(
          icon: Icons.add_circle_outline,
          title: 'Submit Order',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Submit Order tapped'),
        ),
        PortalCard(
          icon: Icons.check_circle_outline,
          title: 'Order Approval',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Order Approval tapped'),
        ),
        PortalCard(
          icon: Icons.receipt_long_outlined,
          title: 'Invoices',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Invoices tapped'),
        ),
        PortalCard(
          icon: Icons.description_outlined,
          title: 'Submit Invoice',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Submit Invoice tapped'),
        ),
        PortalCard(
          icon: Icons.inventory_outlined,
          title: 'Inventory',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Inventory tapped'),
        ),
        PortalCard(
          icon: Icons.folder_outlined,
          title: 'Documents',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Documents tapped'),
        ),
        PortalCard(
          icon: Icons.article_outlined,
          title: 'Templates',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Templates tapped'),
        ),
        PortalCard(
          icon: Icons.confirmation_number_outlined,
          title: 'Tickets',
          subtitle: 'ACCESS PORTAL',
          onTap: () => context.push(TicketsScreen.routeName),
        ),
        PortalCard(
          icon: Icons.dashboard_outlined,
          title: 'Admin Dashboard',
          subtitle: 'ACCESS PORTAL',
          onTap: () => log('Admin Dashboard tapped'),
        ),
      ],
    );
  }

  Widget _buildNotificationBadge() {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        int unreadCount = 0;
        if (state is NotificationsLoaded) {
          unreadCount = state.unreadCount;
        }

        return NotificationBadge(
          count: unreadCount,
          onTap: () => context.push('/notifications'),
          child: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_outlined,
              color: AppColors.textPrimary,
              size: 24.sp,
            ),
          ),
        );
      },
    );
  }
}
