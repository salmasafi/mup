import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:mup_app/features/auth/presentation/views/login_screen.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';
import '../../../../core/services/api_service.dart';

import '../../../../core/widgets/custom_search_bar.dart';
import '../../../notifications/presentation/cubit/notifications_state.dart';
import '../cubit/ticket_cubit.dart';
import '../../domain/entities/ticket_entity.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
// import '../../model/ticket_model.dart'; // Removed as we use Entity

import '../widgets/ticket_card.dart'; // Assuming specific widget file
import '../widgets/stat_card.dart'; // Assuming specific widget file
import '../widgets/edit_ticket_dialog.dart';
import '../widgets/delete_ticket_dialog.dart';
import '../widgets/ticket_details_dialog.dart';
import '../widgets/ticket_badges.dart'; // Assuming this exists or is part of utils
import '../../../../core/helpers/snack_bar_helper.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});

  static const String routeName = '/tickets';

  @override
  State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedTicketType = 'All';
  String _selectedStatus = 'All';
  String _selectedPriority = 'All';
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    // Initialize or fetch tickets
    context.read<TicketCubit>().loadTickets();

    // Initialize notifications if not already done
    _initializeNotificationsIfNeeded();
  }

  void _initializeNotificationsIfNeeded() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = ApiService.currentUserId;
      final appId = ApiService.currentAppId;

      log('Initializing notifications - UserId: $userId, AppId: $appId');

      if (userId != null && appId != null) {
        final notificationsCubit = context.read<NotificationsCubit>();

        // Only initialize if not already loaded or loading
        if (notificationsCubit.state is NotificationsInitial) {
          log('Starting notifications initialization...');
          notificationsCubit.initialize(userId: userId, appId: appId);
        } else {
          log(
            'Notifications already initialized, state: ${notificationsCubit.state.runtimeType}',
          );
        }
      } else {
        log('Cannot initialize notifications - missing userId or appId');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // --- Logic Methods ---

  void _onTicketTypeChanged(String? value) {
    if (value != null) {
      setState(() => _selectedTicketType = value);
      log('Ticket Type changed to: $value');
      // Trigger API refresh if needed, or just filter locally
    }
  }

  List<Ticket> _getFilteredTickets(List<Ticket> tickets) {
    return tickets.where((ticket) {
      final matchesSearch =
          _searchController.text.isEmpty ||
          ticket.title.toLowerCase().contains(
            _searchController.text.toLowerCase(),
          ) ||
          ticket.id.toString().contains(_searchController.text);

      final matchesStatus =
          _selectedStatus == 'All' ||
          (_selectedStatus == 'Open' && ticket.status == 'Open') ||
          (_selectedStatus == 'Prog' &&
              (ticket.status == 'In_Progress' ||
                  ticket.status == 'In Progress')) ||
          (_selectedStatus == 'Clos' && ticket.status == 'Closed') ||
          (_selectedStatus ==
              ticket.status); // Direct match for exact status values

      final matchesPriority =
          _selectedPriority == 'All' ||
          ticket.priority == _selectedPriority ||
          (_selectedPriority == 'Med' && ticket.priority == 'Medium');

      final matchesCategory =
          _selectedCategory == 'All' ||
          (_selectedCategory == 'Tech' && ticket.category == 'Technical') ||
          (_selectedCategory == 'Supp' && ticket.category == 'Support');

      // 'All' vs 'My' (Created) vs 'Assigned'
      final matchesType =
          _selectedTicketType == 'All' ||
          (_selectedTicketType == 'My' &&
              ticket.createdBy.id == ApiService.currentUserId) ||
          (_selectedTicketType == 'Assigned' &&
              ticket.assignedTo?.id == ApiService.currentUserId);

      return matchesSearch &&
          matchesStatus &&
          matchesPriority &&
          matchesCategory &&
          matchesType;
    }).toList();
  }

  // --- UI Builders ---

  Widget _buildTicketsList(List<Ticket> filteredTickets) {
    if (filteredTickets.isEmpty) return _buildEmptyState();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredTickets.length,
      itemBuilder: (context, index) {
        final ticket = filteredTickets[index];
        return TicketCard(
              id: '#${ticket.id}',
              title: ticket.title,
              status: _getStatusBadge(ticket.status),
              priority: _getPriorityBadge(ticket.priority),
              category: _getCategoryBadge(ticket.category ?? 'Technical'),
              createdBy: ticket.createdBy.name,
              assignedTo: ticket.assignedTo?.name ?? 'Unassigned',
              date: _formatDate(ticket.createdAt),
              onView: () => _showTicketDetails(ticket),
              onEdit: () => _editTicket(ticket),
              onDelete: () => _deleteTicket(ticket),
            )
            .animate(delay: (50 * index).ms)
            .fadeIn(duration: 300.ms)
            .slideY(begin: 0.1, duration: 300.ms);
      },
    );
  }

  void _showTicketDetails(Ticket ticket) {
    showDialog(
      context: context,
      builder: (context) => TicketDetailsDialog(
        id: '#${ticket.id}',
        title: ticket.title,
        description: ticket.description,
        status: _getStatusBadge(ticket.status),
        priority: _getPriorityBadge(ticket.priority),
        category: _getCategoryBadge(ticket.category ?? 'Technical'),
        createdBy: ticket.createdBy.name,
        assignedTo: ticket.assignedTo?.name ?? 'Unassigned',
        date: _formatDate(ticket.createdAt),
        comments: ticket.comments,
        onEdit: () => _editTicket(ticket),
        onDelete: () => _deleteTicket(ticket),
        attachments: ticket.attachments,
        createdById: ticket.createdBy.id,
      ),
    );
  }

  void _editTicket(Ticket ticket) {
    showDialog(
      context: context,
      builder: (context) => EditTicketDialog(ticket: ticket),
    );
  }

  void _deleteTicket(Ticket ticket) {
    showDialog(
      context: context,
      builder: (context) => DeleteTicketConfirmationDialog(
        ticket: ticket,
        onConfirmDelete: () {
          context.read<TicketCubit>().deleteTicket(ticket.id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton:
          FloatingActionButton.extended(
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => EditTicketDialog(ticket: null),
              );
            },
            label: Text(
              'New Ticket',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: Sizes.fontSizeBody,
              ),
            ),
            icon: const Icon(Icons.add),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ).animate().scale(
            delay: 500.ms,
            duration: 300.ms,
            curve: Curves.easeOutBack,
          ),
      body: Container(
        decoration: BoxDecoration(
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
              _buildMobileTopBar(),
              Expanded(
                child: MultiBlocListener(
                  listeners: [
                    BlocListener<AuthCubit, AuthState>(
                      listener: (context, state) {
                        if (state is AuthInitial) {
                          context.go(LoginScreen.routeName);
                        }
                      },
                    ),
                  ],
                  child: BlocConsumer<TicketCubit, TicketState>(
                    listener: (context, state) {
                      if (state is TicketError) {
                        SnackBarHelper.showError(context, state.message);
                      }
                      if (state is TicketOperationSuccess) {
                        SnackBarHelper.showSuccess(context, state.message);
                      }
                    },
                    builder: (context, state) {
                      if (state is TicketLoading) {
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      }

                      List<Ticket> currentTickets = [];
                      if (state is TicketsLoaded) {
                        currentTickets = state.tickets;
                      }

                      // Apply local filters
                      final filteredList = _getFilteredTickets(currentTickets);

                      final total = currentTickets.length;
                      final open = currentTickets
                          .where((t) => t.status == 'Open')
                          .length;
                      final progress = currentTickets
                          .where(
                            (t) =>
                                t.status == 'In_Progress' ||
                                t.status == 'In Progress',
                          )
                          .length;
                      final closed = currentTickets
                          .where((t) => t.status == 'Closed')
                          .length;

                      return SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          Sizes.paddingMedium,
                          Sizes.paddingMedium,
                          Sizes.paddingMedium,
                          80.h, // Bottom padding for FAB
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildHeader()
                                .animate()
                                .fadeIn(duration: 400.ms)
                                .slideX(begin: -0.1),
                            SizedBox(height: Sizes.paddingMedium),
                            _buildSearchField()
                                .animate()
                                .fadeIn(delay: 100.ms)
                                .slideY(begin: 0.1),
                            SizedBox(height: Sizes.paddingMedium),
                            _buildStatsCards(
                              total,
                              open,
                              progress,
                              closed,
                            ).animate().fadeIn(delay: 200.ms).scale(),
                            SizedBox(height: Sizes.paddingMedium),
                            _buildFiltersRow().animate().fadeIn(delay: 300.ms),
                            SizedBox(height: Sizes.paddingMedium),

                            // _buildCreateButton removed in favor of FAB
                            _buildResultsHeader(
                              filteredList.length,
                            ).animate().fadeIn(delay: 400.ms),
                            SizedBox(height: Sizes.paddingMedium),
                            _buildTicketsList(filteredList),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMobileTopBar() {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingMedium,
        vertical: 12.h,
      ),
      color: AppColors.primary, // Solid primary color for strict look
      child: Row(
        children: [
          InkWell(
            onTap: () => context.pop(),
            child: Icon(Icons.arrow_back, color: Colors.white, size: 22.sp),
          ),
          SizedBox(width: 12.w),
          Text(
            'Tickets',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
          Spacer(),
          // Minimized actions
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              int unreadCount = 0;
              if (state is NotificationsLoaded) {
                unreadCount = state.unreadCount;
              }

              return Stack(
                children: [
                  IconButton(
                    onPressed: () => context.push('/notifications'),
                    icon: Icon(
                      Icons.notifications_outlined,
                      color: Colors.white,
                      size: 22.sp,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16.w,
                          minHeight: 16.w,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : '$unreadCount',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(width: 8.w),
          IconButton(
            onPressed: () {
              context.read<AuthCubit>().logout();
            },
            icon: Icon(Icons.logout_rounded, color: Colors.white, size: 22.sp),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
        ],
      ),
    );
  }

  // Header removed to save space as it's now in AppBar
  Widget _buildHeader() {
    return SizedBox.shrink();
  }

  Widget _buildStatsCards(int total, int open, int progress, int closed) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'Total Tickets',
                count: '$total',
                icon: Icons.confirmation_number_outlined,
                iconColor: Colors.white,
                // gradient removed, basic consistent cards
              ),
            ),
            SizedBox(width: 8.w), // Minimized gap
            Expanded(
              child: StatCard(
                title: 'Open',
                count: '$open',
                icon: Icons.folder_open_outlined,
                iconColor: Colors.white,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h), // Minimized gap
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: 'In Progress',
                count: '$progress',
                icon: Icons.timelapse_rounded,
                iconColor: Colors.white,
              ),
            ),
            SizedBox(width: 8.w), // Minimized gap
            Expanded(
              child: StatCard(
                title: 'Closed',
                count: '$closed',
                icon: Icons.check_circle_outline,
                iconColor: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return CustomSearchBar(
      controller: _searchController, // Pass the controller
      hintText: 'Search Tickets',
      onChanged: (value) {
        setState(() {}); // rebuild filters
      },
    );
  }

  Widget _buildFiltersRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: Sizes.paddingSmall),
      child: Row(
        children: [
          _buildFilterGroup(
            'Visibility',
            ['All', 'My', 'Assigned'],
            _selectedTicketType,
            (val) {
              if (val != null) _onTicketTypeChanged(val);
            },
          ),
          _buildVerticalDivider(),
          _buildFilterGroup(
            'Status',
            ['All', 'Open', 'Prog', 'Clos'],
            _selectedStatus,
            (val) {
              if (val != null) {
                setState(() => _selectedStatus = val);
              }
            },
          ),
          _buildVerticalDivider(),
          _buildFilterGroup(
            'Priority',
            ['All', 'High', 'Med', 'Low'],
            _selectedPriority,
            (val) {
              if (val != null) {
                setState(() => _selectedPriority = val);
              }
            },
          ),
          _buildVerticalDivider(),
          _buildFilterGroup('Cat', ['All', 'Tech', 'Supp'], _selectedCategory, (
            val,
          ) {
            if (val != null) {
              setState(() => _selectedCategory = val);
            }
          }),
        ],
      ),
    );
  }

  Widget _buildVerticalDivider() {
    return Container(
      height: 20.h,
      width: 1.5.w,
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(1.r),
      ),
    );
  }

  Widget _buildFilterGroup(
    String label,
    List<String> options,
    String selectedValue,
    Function(String?) onSelected,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.textPrimary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = selectedValue == option;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  if (!isSelected) onSelected(option);
                },
                borderRadius: BorderRadius.circular(10.r),
                child: AnimatedContainer(
                  duration: 250.ms,
                  curve: Curves.easeOutCubic,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10.r),
                    boxShadow: [
                      if (isSelected)
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                    ],
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      fontSize: 13.sp,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textPrimary.withValues(alpha: 0.6),
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Results',
          style: TextStyle(
            fontSize: Sizes.fontSizeSubtitle,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
            letterSpacing: 0.3,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Sizes.paddingSmall * 0.5,
            vertical: Sizes.paddingSmall * 0.25,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
            border: Border.all(
              color: AppColors.textPrimary.withValues(alpha: 0.2),
              width: 1.w,
            ),
          ),
          child: Text(
            '$count ${count == 1 ? 'ticket' : 'tickets'}',
            style: TextStyle(
              fontSize: Sizes.fontSizeBody * 0.9,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingLarge),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(24.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
                width: 2.w,
              ),
            ),
            child: Icon(
              Icons.search_off,
              size: 48.w,
              color: AppColors.primary.withValues(alpha: 0.6),
            ),
          ),
          SizedBox(height: Sizes.paddingMedium),
          Text(
            'No tickets found',
            style: TextStyle(
              fontSize: Sizes.fontSizeSubtitle,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: Sizes.paddingSmall),
          Text(
            'Try adjusting your filters or search query',
            style: TextStyle(
              fontSize: Sizes.fontSizeBody,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary.withValues(alpha: 0.8),
              letterSpacing: 0.2,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: Sizes.paddingMedium),
          InkWell(
            onTap: () {
              setState(() {
                _searchController.clear();
                _selectedStatus = 'All';
                _selectedPriority = 'All';
                _selectedCategory = 'All';
                _selectedTicketType = 'All';
              });
            },
            borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingLarge,
                vertical: Sizes.paddingMedium,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  width: 1.w,
                ),
              ),
              child: Text(
                'Clear Filters',
                style: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Methods ---

  String _formatDate(DateTime date) {
    // Simple format without extra dependencies
    return "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute}";
  }

  Widget _getStatusBadge(String status) {
    if (status == 'Open') return TicketBadges.open();
    if (status == 'In_Progress' || status == 'In Progress') {
      return TicketBadges.inProgress();
    }
    if (status == 'Closed') return TicketBadges.closed();
    return TicketBadges.open(); // Default
  }

  Widget _getPriorityBadge(String priority) {
    if (priority == 'High') return TicketBadges.high();
    if (priority == 'Medium') return TicketBadges.medium();
    if (priority == 'Low') return TicketBadges.low();
    return TicketBadges.medium();
  }

  Widget _getCategoryBadge(String category) {
    if (category == 'Technical') return TicketBadges.technical();
    if (category == 'Support') return TicketBadges.support();
    return TicketBadges.technical();
  }
}
