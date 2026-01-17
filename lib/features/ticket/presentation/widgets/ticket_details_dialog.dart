import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';
import '../../cubit/ticket_cubit.dart';
import '../../../../core/services/api_service.dart';
import '../../domain/entities/ticket_entity.dart';

class TicketDetailsDialog extends StatefulWidget {
  final String id;
  final String title;
  final String description;
  final Widget status;
  final Widget priority;
  final Widget category;
  final String createdBy;
  final int createdById;
  final String assignedTo;
  final String date;
  final List<TicketComment> comments;
  final List<TicketAttachment> attachments;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const TicketDetailsDialog({
    super.key,
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.category,
    required this.createdBy,
    required this.assignedTo,
    required this.date,
    required this.comments,
    required this.attachments,
    required this.onEdit,
    required this.onDelete,
    required this.createdById,
  });

  @override
  State<TicketDetailsDialog> createState() => _TicketDetailsDialogState();
}

class _TicketDetailsDialogState extends State<TicketDetailsDialog> {
  final _commentController = TextEditingController();

  // تنظيف المعرف من علامة # للاستخدام في الـ API
  String get cleanId => widget.id.replaceAll('#', '');

  // جلب معرف المستخدم الحالي من ApiService للمقارنة
  final int? currentUserId = ApiService.currentUserId;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TicketCubit, TicketState>(
      listener: (context, state) {
        if (state is TicketOperationSuccess) {
          // يمكن إضافة رسالة نجاح هنا إذا أردت
          // ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        // إدارة القائمة محلياً لتحديثها فورياً عند وصول بيانات جديدة
        List<TicketComment> displayComments = widget.comments;
        List<TicketAttachment> displayAttachments = widget.attachments;

        if (state is TicketsLoaded) {
          try {
            // البحث عن التيكت الحالي في القائمة المحدثة
            final updatedTicket = state.tickets.firstWhere(
              (t) => t.id.toString() == cleanId,
            );

            // تحديث قائمة التعليقات من البيانات الجديدة
            displayComments = updatedTicket.comments;
            displayAttachments = updatedTicket.attachments;
          } catch (e) {
            // في حال عدم العثور على التيكت (مثلاً تم حذفه)، نبقي البيانات القديمة
          }
        }

        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.all(Sizes.paddingMedium),
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.9,
              maxWidth: 900,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0E7490),
                  Color(0xFF0891A8),
                  Color(0xFF06B6D4),
                ],
                stops: [0.0, 0.5, 1.0],
              ),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTopBar(),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(Sizes.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        SizedBox(height: Sizes.paddingLarge),
                        _buildDescription(),
                        SizedBox(height: Sizes.paddingLarge),
                        _buildInfo(),
                        SizedBox(height: Sizes.paddingLarge),
                        _buildAttachments(displayAttachments),
                        SizedBox(height: Sizes.paddingLarge),
                        _buildComments(displayComments),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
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
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          InkWell(
            onTap: () => context.pop(),
            borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingMedium,
                vertical: Sizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
                border: Border.all(
                  color: AppColors.textPrimary.withValues(alpha: 0.2),
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.arrow_back,
                    color: AppColors.textPrimary,
                    size: Sizes.iconSize,
                  ),
                  SizedBox(width: Sizes.paddingSmall),
                  Text(
                    'Back',
                    style: TextStyle(
                      fontSize: Sizes.fontSizeSubtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () {
              context.pop();
              widget.onEdit();
            },
            borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingMedium,
                vertical: Sizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
                border: Border.all(
                  color: AppColors.textPrimary.withValues(alpha: 0.2),
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.edit_outlined,
                    color: AppColors.textPrimary,
                    size: Sizes.iconSize,
                  ),
                  SizedBox(width: Sizes.paddingSmall),
                  Text(
                    'Edit',
                    style: TextStyle(
                      fontSize: Sizes.fontSizeSubtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.of(context).pop();
              widget.onDelete();
            },
            borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Sizes.paddingMedium,
                vertical: Sizes.paddingSmall,
              ),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(Sizes.borderRadiusLarge),
                border: Border.all(
                  color: AppColors.error.withValues(alpha: 0.4),
                  width: 1.w,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.delete_outline,
                    color: AppColors.textPrimary,
                    size: Sizes.iconSize,
                  ),
                  SizedBox(width: Sizes.paddingSmall),
                  Text(
                    'Delete',
                    style: TextStyle(
                      fontSize: Sizes.fontSizeSubtitle,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: TextStyle(
                    fontSize: Sizes.fontSizeTitle,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Text(
                widget.id,
                style: TextStyle(
                  fontSize: Sizes.fontSizeTitle,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.paddingMedium),
          Wrap(
            spacing: Sizes.paddingSmall,
            runSpacing: Sizes.paddingSmall,
            children: [widget.status, widget.priority, widget.category],
          ),
        ],
      ),
    );
  }

  Widget _buildDescription() {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Describe the issue',
            style: TextStyle(
              fontSize: Sizes.fontSizeSubtitle * 1.1,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary.withValues(alpha: 0.9),
              letterSpacing: 0.3,
            ),
          ),
          SizedBox(height: Sizes.paddingSmall),
          Text(
            widget.description.isEmpty
                ? 'No description provided'
                : widget.description,
            style: TextStyle(
              fontSize: Sizes.fontSizeBody,
              fontWeight: FontWeight.w400,
              color: AppColors.textPrimary,
              letterSpacing: 0.2,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfo() {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.person_outline, 'Created by:', widget.createdBy),
          SizedBox(height: Sizes.paddingSmall),
          _buildInfoRow(
            Icons.person_outline,
            'Assigned to:',
            widget.assignedTo,
          ),
          SizedBox(height: Sizes.paddingSmall),
          _buildInfoRow(Icons.calendar_today_outlined, '', widget.date),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: Sizes.iconSize,
          color: AppColors.textSecondary.withValues(alpha: 0.7),
        ),
        SizedBox(width: Sizes.paddingSmall),
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: Sizes.fontSizeBody,
              fontWeight: FontWeight.w400,
              color: AppColors.textSecondary.withValues(alpha: 0.8),
              letterSpacing: 0.2,
            ),
          ),
          SizedBox(width: Sizes.paddingSmall * 0.5),
        ],
        Text(
          value,
          style: TextStyle(
            fontSize: Sizes.fontSizeBody,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildAttachments(List<TicketAttachment> attachments) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.attach_file,
                color: AppColors.textPrimary,
                size: Sizes.iconSize,
              ),
              SizedBox(width: Sizes.paddingSmall),
              Text(
                'Attachments (${attachments.length})',
                style: TextStyle(
                  fontSize: Sizes.fontSizeSubtitle * 1.1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.paddingLarge),
          if (attachments.isEmpty)
            Center(
              child: Text(
                'No attachments yet',
                style: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary.withValues(alpha: 0.8),
                  letterSpacing: 0.2,
                ),
              ),
            )
          else
            ...attachments.map(
              (attachment) => _buildAttachmentItem(attachment),
            ),
        ],
      ),
    );
  }

  Widget _buildAttachmentItem(TicketAttachment attachment) {
    // التحقق من صلاحية الحذف (فقط لصاحب التيكت)
    // يجب تمرير createdById من الـ widget
    final bool canDelete =
        currentUserId != null && widget.createdById == currentUserId;

    // استخراج التاريخ والوقت
    final formattedDate =
        "${attachment.uploadedAt.day.toString().padLeft(2, '0')} "
        "${_getMonthName(attachment.uploadedAt.month)} "
        "${attachment.uploadedAt.year} "
        "${attachment.uploadedAt.hour.toString().padLeft(2, '0')}:"
        "${attachment.uploadedAt.minute.toString().padLeft(2, '0')}";

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.paddingMedium),
      padding: EdgeInsets.all(Sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1.w,
        ),
      ),
      child: Row(
        children: [
          // أيقونة الملف
          Container(
            padding: EdgeInsets.all(Sizes.paddingSmall),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusSmall),
            ),
            child: Icon(
              _getFileIcon(attachment.fileName),
              color: AppColors.textPrimary,
              size: Sizes.iconSize * 1.2,
            ),
          ),
          SizedBox(width: Sizes.paddingMedium),

          // معلومات الملف
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attachment.fileName,
                  style: TextStyle(
                    fontSize: Sizes.fontSizeBody,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: Sizes.fontSizeBody * 0.85,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),

          // زر التحميل (دائماً ظاهر)
          InkWell(
            onTap: () => _downloadAttachment(attachment),
            borderRadius: BorderRadius.circular(Sizes.borderRadiusSmall),
            child: Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: Color(0xFF0891A8).withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(Sizes.borderRadiusSmall),
              ),
              child: Icon(
                Icons.download_rounded,
                color: AppColors.textPrimary,
                size: Sizes.iconSize,
              ),
            ),
          ),

          // زر الحذف (فقط لصاحب التيكت)
          if (canDelete) ...[
            SizedBox(width: 8.w),
            InkWell(
              onTap: () => _showDeleteAttachmentDialog(attachment),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusSmall),
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(Sizes.borderRadiusSmall),
                ),
                child: Icon(
                  Icons.delete_outline,
                  color: AppColors.textPrimary,
                  size: Sizes.iconSize,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // دالة لاختيار أيقونة الملف حسب الامتداد
  IconData _getFileIcon(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    switch (extension) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
        return Icons.image;
      case 'zip':
      case 'rar':
        return Icons.folder_zip;
      default:
        return Icons.insert_drive_file;
    }
  }

  // دالة لإرجاع اسم الشهر
  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  // دالة التحميل
  Future<void> _downloadAttachment(TicketAttachment attachment) async {
    try {
      // إظهار رسالة البداية
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 16),
              Expanded(child: Text('Downloading ${attachment.fileName}...')),
            ],
          ),
          backgroundColor: AppColors.primary,
          duration: Duration(seconds: 2),
        ),
      );

      // بناء الـ URL الكامل
      final fullUrl =
          'https://dev.portal.mavoid.com/api/v2/${attachment.filePath}';

      // استدعاء دالة التحميل من الـ Cubit
      await context.read<TicketCubit>().downloadAttachment(
        fullUrl,
        attachment.fileName,
      );
    } catch (e) {
      log('Download error: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download file: ${e.toString()}'),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  // دالة حذف المرفق
  void _showDeleteAttachmentDialog(TicketAttachment attachment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0E7490),
        title: const Text(
          'Delete Attachment',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Are you sure you want to delete "${attachment.fileName}"?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              // استدعاء دالة الحذف من الـ Cubit
              context.read<TicketCubit>().deleteAttachment(attachment.id);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComments(List<TicketComment> commentsList) {
    return Container(
      padding: EdgeInsets.all(Sizes.paddingLarge),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.comment_outlined,
                color: AppColors.textPrimary,
                size: Sizes.iconSize,
              ),
              SizedBox(width: Sizes.paddingSmall),
              Text(
                'Comments (${commentsList.length})',
                style: TextStyle(
                  fontSize: Sizes.fontSizeSubtitle * 1.1,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
          SizedBox(height: Sizes.paddingMedium),
          _buildCommentInput(),
          if (commentsList.isNotEmpty) ...[
            SizedBox(height: Sizes.paddingMedium),
            ...commentsList.map((comment) => _buildCommentItem(comment)),
          ],
        ],
      ),
    );
  }

  Widget _buildCommentInput() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: Sizes.paddingMedium,
              vertical: Sizes.paddingSmall,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
              border: Border.all(
                color: AppColors.textPrimary.withValues(alpha: 0.2),
                width: 1.w,
              ),
            ),
            child: TextField(
              controller: _commentController,
              maxLines: 3,
              style: TextStyle(
                fontSize: Sizes.fontSizeBody,
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Write a comment...',
                hintStyle: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  color: AppColors.textSecondary.withValues(alpha: 0.6),
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ),
        SizedBox(width: Sizes.paddingSmall),
        InkWell(
          onTap: () async {
            if (_commentController.text.trim().isNotEmpty) {
              await context.read<TicketCubit>().addComment(
                cleanId,
                _commentController.text.trim(),
              );
              _commentController.clear();
            }
          },
          borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
          child: Container(
            padding: EdgeInsets.all(Sizes.paddingMedium),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
              border: Border.all(
                color: AppColors.textPrimary.withValues(alpha: 0.3),
                width: 1.w,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.send,
                  color: AppColors.textPrimary,
                  size: Sizes.iconSize,
                ),
                SizedBox(width: Sizes.paddingSmall * 0.5),
                Text(
                  'Send',
                  style: TextStyle(
                    fontSize: Sizes.fontSizeBody,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCommentItem(TicketComment comment) {
    final bool isMyComment =
        currentUserId != null && comment.user.id == currentUserId;

    final formattedDate =
        "${comment.createdAt.year}-${comment.createdAt.month}-${comment.createdAt.day} ${comment.createdAt.hour}:${comment.createdAt.minute}";

    return Container(
      margin: EdgeInsets.only(bottom: Sizes.paddingMedium),
      padding: EdgeInsets.all(Sizes.paddingMedium),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    size: Sizes.smallIconSize,
                    color: AppColors.textSecondary.withValues(alpha: 0.7),
                  ),
                  SizedBox(width: Sizes.paddingSmall * 0.5),
                  Text(
                    comment.user.name,
                    style: TextStyle(
                      fontSize: Sizes.fontSizeBody,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(width: Sizes.paddingSmall),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: Sizes.fontSizeBody * 0.9,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              if (isMyComment)
                Row(
                  children: [
                    InkWell(
                      onTap: () => _showEditCommentDialog(comment),
                      borderRadius: BorderRadius.circular(
                        Sizes.borderRadiusSmall,
                      ),
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(
                            Sizes.borderRadiusSmall,
                          ),
                        ),
                        child: Icon(
                          Icons.edit_outlined,
                          size: Sizes.smallIconSize,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    InkWell(
                      onTap: () => _showDeleteCommentDialog(comment),
                      borderRadius: BorderRadius.circular(
                        Sizes.borderRadiusSmall,
                      ),
                      child: Container(
                        padding: EdgeInsets.all(6.w),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(
                            Sizes.borderRadiusSmall,
                          ),
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          size: Sizes.smallIconSize,
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          SizedBox(height: Sizes.paddingSmall),
          Text(
            comment.comment,
            style: TextStyle(
              fontSize: Sizes.fontSizeBody,
              fontWeight: FontWeight.w400,
              color: AppColors.textPrimary,
              letterSpacing: 0.2,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  void _showEditCommentDialog(TicketComment comment) {
    final editController = TextEditingController(text: comment.comment);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0E7490),
        title: const Text(
          'Edit Comment',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: editController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Update your comment...',
            hintStyle: TextStyle(color: Colors.white70),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white70),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              if (editController.text.trim().isNotEmpty) {
                context.read<TicketCubit>().updateComment(
                  comment.id,
                  editController.text.trim(),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteCommentDialog(TicketComment comment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0E7490),
        title: const Text(
          'Delete Comment',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this comment?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<TicketCubit>().deleteComment(comment.id);
              Navigator.pop(context);
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }
}
