// edit_ticket_dialog.dart

import 'dart:developer';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/sizes.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_dropdown.dart';
import '../../../department/cubit/department_cubit.dart';

import '../../../employee/cubit/employee_cubit.dart';
import '../../cubit/ticket_cubit.dart';
import '../../domain/entities/ticket_entity.dart';

class EditTicketDialog extends StatefulWidget {
  final Ticket? ticket; // null = Create, value = Edit

  const EditTicketDialog({super.key, this.ticket});

  @override
  State<EditTicketDialog> createState() => _EditTicketDialogState();
}

class _EditTicketDialogState extends State<EditTicketDialog> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;

  // القوائم
  final List<String> _statusItems = ['Open', 'In Progress', 'Closed'];
  final List<String> _priorityItems = ['High', 'Medium', 'Low'];
  final List<String> _categoryItems = ['Technical', 'Support', 'Other'];

  // قوائم ديناميكية
  List<String> _assigneeItems = [];
  List<String> _departmentItems = [];

  Map<String, int> _employeeMap = {};
  Map<String, int> _departmentMap = {};

  late String _selectedStatus;
  late String _selectedPriority;
  late String _selectedCategory;

  // متغيرات التعيين
  bool _isEmployeeSelected = true; // الافتراضي للموظف حسب طلبك
  String? _selectedAssignee;
  String? _selectedDepartment;

  bool _isLoadingEmployees = true;
  bool _isLoadingDepartments = true;

  // للمرفقات
  List<File> _selectedFiles = [];

  bool get isEditing => widget.ticket != null;

  @override
  void initState() {
    super.initState();

    // 1. تهيئة النصوص
    _titleController = TextEditingController(text: widget.ticket?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.ticket?.description ?? '',
    );

    // 2. تهيئة الحالة (مع معالجة اختلاف التسميات)
    String incomingStatus = widget.ticket?.status ?? 'Open';
    if (incomingStatus == 'In_Progress') incomingStatus = 'In Progress';
    _selectedStatus = _statusItems.contains(incomingStatus)
        ? incomingStatus
        : 'Open';

    // 3. تهيئة الأولوية
    _selectedPriority = widget.ticket?.priority ?? 'Medium';
    if (!_priorityItems.contains(_selectedPriority)) {
      _selectedPriority = 'Medium';
    }

    // 4. تهيئة التصنيف
    _selectedCategory = widget.ticket?.category ?? 'Technical';
    if (!_categoryItems.contains(_selectedCategory)) {
      _selectedCategory = 'Technical';
    }

    // 5. تهيئة الموظف أو القسم بناءً على التيكت الحالي
    int? incomingAssigneeId = widget.ticket?.assignedTo?.id;
    String incomingAssigneeName = widget.ticket?.assignedTo?.name ?? '';
    String incomingAssigneeEmail = widget.ticket?.assignedTo?.email ?? '';

    int? incomingDepartmentId = widget.ticket?.department?.id;
    String incomingDepartmentName = widget.ticket?.department?.name ?? '';

    if (incomingAssigneeId != null) {
      _selectedAssignee = '$incomingAssigneeName ($incomingAssigneeEmail)';
      _isEmployeeSelected = true;
    } else if (incomingDepartmentId != null) {
      _selectedDepartment = incomingDepartmentName;
      _isEmployeeSelected = false;
    } else {
      _isEmployeeSelected = true; // افتراضي: موظف
    }

    // تحميل البيانات قبل عرض الديالوج (سيتم التحميل في initState)
    context.read<EmployeeCubit>().loadEmployees();
    context.read<DepartmentCubit>().loadDepartments();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
    );
    if (result != null) {
      setState(() {
        _selectedFiles.addAll(result.paths.map((path) => File(path!)));
      });
    }
  }

  void _onSave() {
    // Enhanced validation
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    
    if (title.isEmpty) {
      _showErrorSnackBar('Please enter a ticket title');
      return;
    }
    
    if (description.isEmpty) {
      _showErrorSnackBar('Please enter a ticket description');
      return;
    }
    
    if (title.length < 3) {
      _showErrorSnackBar('Title must be at least 3 characters long');
      return;
    }
    
    if (description.length < 10) {
      _showErrorSnackBar('Description must be at least 10 characters long');
      return;
    }

    final Map<String, dynamic> data = {
      'title': title,
      'description': description,
      'status': _selectedStatus == 'In Progress'
          ? 'In_Progress'
          : _selectedStatus,
      'priority': _selectedPriority,
      'category': _selectedCategory,
    };

    // Assignment logic
    if (_isEmployeeSelected) {
      if (_selectedAssignee != null &&
          _selectedAssignee != 'Unassigned' &&
          _employeeMap.containsKey(_selectedAssignee)) {
        data['assigned_to'] = _employeeMap[_selectedAssignee];
      }
    } else {
      if (_selectedDepartment != null &&
          _selectedDepartment != 'Unassigned' &&
          _departmentMap.containsKey(_selectedDepartment)) {
        data['department_id'] = _departmentMap[_selectedDepartment];
      }
    }

    log('Sending data: $data');
    log('Files count: ${_selectedFiles.length}');

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Dialog(
        backgroundColor: Colors.transparent,
        child: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );

    if (isEditing) {
      context.read<TicketCubit>().updateTicket(
        widget.ticket!.id,
        data,
        files: _selectedFiles.isEmpty ? null : _selectedFiles,
      );
    } else {
      context.read<TicketCubit>().createTicket(
        data,
        files: _selectedFiles.isEmpty ? null : _selectedFiles,
      );
    }

    context.pop();
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(Sizes.paddingMedium),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<EmployeeCubit, EmployeeState>(
          listener: (context, state) {
            if (state is EmployeesLoaded) {
              setState(() {
                _assigneeItems =
                    ['Unassigned'] +
                    state.employees
                        .map((e) => '${e.name} (${e.email})')
                        .toList();
                _employeeMap = {
                  for (var e in state.employees) '${e.name} (${e.email})': e.id,
                };
                _isLoadingEmployees = false;
                // تهيئة المختار إذا كان موجوداً (خاصة في التعديل)
                if (_selectedAssignee != null &&
                    _assigneeItems.contains(_selectedAssignee)) {
                  // جيد، يحتفظ بالقيمة الموجودة
                } else {
                  _selectedAssignee = 'Unassigned';
                }
              });
            } else if (state is EmployeeError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to load employees: ${state.message}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
        BlocListener<DepartmentCubit, DepartmentState>(
          listener: (context, state) {
            if (state is DepartmentsLoaded) {
              setState(() {
                _departmentItems =
                    ['Unassigned'] +
                    state.departments.map((d) => d.name).toList();
                _departmentMap = {
                  for (var d in state.departments) d.name: d.id,
                };
                _isLoadingDepartments = false;
                // تهيئة المختار إذا كان موجوداً (خاصة في التعديل)
                if (_selectedDepartment != null &&
                    _departmentItems.contains(_selectedDepartment)) {
                  // جيد، يحتفظ بالقيمة الموجودة
                } else {
                  _selectedDepartment = 'Unassigned';
                }
              });
            } else if (state is DepartmentError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to load departments: ${state.message}'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(Sizes.paddingMedium),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.9,
            maxWidth: 900,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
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
              _buildTopBar(),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(Sizes.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        'Title *',
                        _titleController,
                        'Enter ticket title',
                      ),
                      SizedBox(height: Sizes.paddingMedium),
                      _buildTextField(
                        'Description *',
                        _descriptionController,
                        'Describe the issue in detail',
                        maxLines: 5,
                      ),
                      SizedBox(height: Sizes.paddingMedium),
                      _buildPriorityAndCategoryRow(),
                      SizedBox(height: Sizes.paddingMedium),

                      // قسم التعيين الجديد (Toggle + Dropdown)
                      Text(
                        'Assign To',
                        style: TextStyle(
                          fontSize: Sizes.fontSizeBody,
                          color: AppColors.textSecondary.withValues(alpha: 0.9),
                        ),
                      ),
                      SizedBox(height: Sizes.spacingXSmall),
                      _buildAssigneeToggle(),
                      SizedBox(height: Sizes.paddingMedium),
                      _buildAssigneeDropdown(), // يظهر بناءً على الاختيار

                      SizedBox(height: Sizes.paddingMedium),
                      _buildAttachments(),
                      SizedBox(height: Sizes.paddingLarge),
                      _buildButtons(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- Widgets ---

  Widget _buildAssigneeToggle() {
    return Row(
      children: [
        Expanded(
          child: _buildToggleButton(
            label: 'Department',
            icon: Icons.domain, // أيقونة المبنى
            isSelected: !_isEmployeeSelected,
            onTap: () => setState(() => _isEmployeeSelected = false),
          ),
        ),
        SizedBox(width: Sizes.paddingMedium),
        Expanded(
          child: _buildToggleButton(
            label: 'Employee',
            icon: Icons.people_outline, // أيقونة الأشخاص
            isSelected: _isEmployeeSelected,
            onTap: () => setState(() => _isEmployeeSelected = true),
          ),
        ),
      ],
    );
  }

  Widget _buildToggleButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          // تغيير اللون بناءً على الاختيار (غامق للمختار، شفاف لغير المختار)
          color: isSelected
              ? const Color(
                  0xFF155E75,
                ) // لون غامق مشابه للصورة (Dark Cyan/Blue)
              : Colors.white.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : Colors.white.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: Sizes.iconSize * 0.8),
            SizedBox(width: 8.w),
            Text(
              label,
              style: TextStyle(
                fontSize: Sizes.fontSizeBody,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAssigneeDropdown() {
    bool isLoading = _isEmployeeSelected
        ? _isLoadingEmployees
        : _isLoadingDepartments;

    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_isEmployeeSelected) {
      // عرض قائمة الموظفين
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Employee',
            style: TextStyle(
              fontSize: Sizes.fontSizeBody,
              color: AppColors.textSecondary.withValues(alpha: 0.9),
            ),
          ),
          SizedBox(height: Sizes.spacingXSmall),
          CustomDropdown(
            value: _selectedAssignee ?? 'Unassigned',
            hint: 'Unassigned',
            items: _assigneeItems,
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedAssignee = value);
              }
            },
          ),
        ],
      );
    } else {
      // عرض قائمة الأقسام
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Select Department',
            style: TextStyle(
              fontSize: Sizes.fontSizeBody,
              color: AppColors.textSecondary.withValues(alpha: 0.9),
            ),
          ),
          SizedBox(height: Sizes.spacingXSmall),
          CustomDropdown(
            value: _selectedDepartment ?? 'Unassigned',
            hint: 'Unassigned',
            items: _departmentItems,
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedDepartment = value);
              }
            },
          ),
          SizedBox(height: 4.h),
          Text(
            'The ticket will be visible to all employees in this department',
            style: TextStyle(
              fontSize: Sizes.fontSizeBody * 0.8,
              color: Colors.white70,
            ),
          ),
        ],
      );
    }
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: Sizes.fontSizeBody,
            color: AppColors.textSecondary.withValues(alpha: 0.9),
          ),
        ),
        SizedBox(height: Sizes.spacingXSmall),
        Container(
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
            controller: controller,
            maxLines: maxLines,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: Sizes.fontSizeBody,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.textSecondary.withValues(alpha: 0.6),
                fontSize: Sizes.fontSizeBody,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriorityAndCategoryRow() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Priority',
                style: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                ),
              ),
              SizedBox(height: Sizes.spacingXSmall),
              CustomDropdown(
                value: _selectedPriority,
                items: _priorityItems,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedPriority = value);
                  }
                },
              ),
            ],
          ),
        ),
        SizedBox(width: Sizes.paddingMedium),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Category',
                style: TextStyle(
                  fontSize: Sizes.fontSizeBody,
                  color: AppColors.textSecondary.withValues(alpha: 0.9),
                ),
              ),
              SizedBox(height: Sizes.spacingXSmall),
              CustomDropdown(
                value: _selectedCategory,
                items: _categoryItems,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAttachments() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attachments',
          style: TextStyle(
            fontSize: Sizes.fontSizeBody,
            color: AppColors.textSecondary.withValues(alpha: 0.9),
          ),
        ),
        SizedBox(height: Sizes.spacingXSmall),
        InkWell(
          onTap: _pickFiles,
          borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.upload,
                  color: AppColors.textPrimary,
                  size: Sizes.iconSize,
                ),
                SizedBox(width: Sizes.paddingSmall),
                Text(
                  'Add File',
                  style: TextStyle(
                    fontSize: Sizes.fontSizeBody,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_selectedFiles.isNotEmpty) SizedBox(height: Sizes.spacingXSmall),
        if (_selectedFiles.isNotEmpty)
          Wrap(
            children: _selectedFiles
                .map(
                  (file) => Padding(
                    padding: EdgeInsets.only(
                      right: Sizes.paddingSmall,
                      top: Sizes.paddingSmall,
                    ),
                    child: Chip(
                      label: Text(file.path.split('/').last),
                      onDeleted: () =>
                          setState(() => _selectedFiles.remove(file)),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }

  Widget _buildButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        CustomButton(
          text: 'Cancel',
          onPressed: () => context.pop(),
          backgroundColor: AppColors.primary.withValues(alpha: 0.3),
        ),
        SizedBox(width: Sizes.paddingMedium),
        CustomButton(
          text: isEditing ? 'Save Changes' : 'Create Ticket',
          onPressed: _onSave,
          backgroundColor: AppColors.secondary.withValues(alpha: 0.8),
        ),
      ],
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isEditing ? 'Edit Ticket' : 'Create Ticket',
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
}
