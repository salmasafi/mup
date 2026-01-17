import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';
import '../../domain/entities/ticket_entity.dart';

class DeleteTicketConfirmationDialog extends StatelessWidget {
  final Ticket ticket; // Pass the ticket for context if needed
  final VoidCallback onConfirmDelete;

  const DeleteTicketConfirmationDialog({
    super.key,
    required this.ticket,
    required this.onConfirmDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(Sizes.paddingMedium),
      child: Container(
        constraints: BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0E7490), Color(0xFF0891A8), Color(0xFF06B6D4)],
            stops: [0.0, 0.5, 1.0],
          ),
          borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildTopBar(context),
            Padding(
              padding: EdgeInsets.all(Sizes.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Are you sure you want to delete this ticket?',
                    style: TextStyle(
                      fontSize: Sizes.fontSizeSubtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                      letterSpacing: 0.3,
                    ),
                  ),
                  SizedBox(height: Sizes.paddingSmall),
                  Text(
                    'This action cannot be undone.',
                    style: TextStyle(
                      fontSize: Sizes.fontSizeBody,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary.withValues(alpha: 0.9),
                    ),
                  ),
                  SizedBox(height: Sizes.paddingLarge),
                  _buildButtons(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingMedium),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.15),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(Sizes.borderRadiusMedium),
          topRight: Radius.circular(Sizes.borderRadiusMedium),
        ),
        border: Border(
          bottom: BorderSide(
            color: AppColors.textPrimary.withValues(alpha: 0.1),
            width: 1.w,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Confirm Deletion',
            style: TextStyle(
              fontSize: Sizes.fontSizeTitle,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              letterSpacing: 0.5,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.close,
              color: AppColors.textPrimary,
              size: Sizes.iconSize,
            ),
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        InkWell(
          onTap: () => context.pop(),
          borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingLarge,
              vertical: Sizes.paddingMedium,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
              border: Border.all(
                color: AppColors.textPrimary.withValues(alpha: 0.2),
                width: 1.w,
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: Sizes.fontSizeSubtitle,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
        SizedBox(width: Sizes.paddingMedium),
        InkWell(
          onTap: () {
            onConfirmDelete();
            context.pop();
          },
          borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingLarge,
              vertical: Sizes.paddingMedium,
            ),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
              border: Border.all(
                color: AppColors.error.withValues(alpha: 0.4),
                width: 1.w,
              ),
            ),
            child: Text(
              'Delete',
              style: TextStyle(
                fontSize: Sizes.fontSizeSubtitle,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
