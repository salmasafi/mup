import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/colors.dart';

enum SnackBarType { success, error, info }

class SnackBarHelper {
  static OverlayEntry? _overlayEntry;
  static Timer? _timer;

  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    // Cancel any existing timer and remove existing entry
    _timer?.cancel();
    _overlayEntry?.remove();
    _overlayEntry = null;

    // Create new entry
    _overlayEntry = _createOverlayEntry(context, message, type);

    // Use the root navigator overlay to ensure it's above dialogs
    final overlay = Navigator.of(context, rootNavigator: true).overlay;
    if (overlay != null) {
      overlay.insert(_overlayEntry!);

      _timer = Timer(duration, () {
        _hide();
      });
    }
  }

  static void showSuccess(BuildContext context, String message) {
    show(context, message: message, type: SnackBarType.success);
  }

  static void showError(BuildContext context, String message) {
    show(context, message: message, type: SnackBarType.error);
  }

  static void _hide() {
    _overlayEntry?.remove();
    _overlayEntry = null;
    _timer?.cancel();
    _timer = null;
  }

  static OverlayEntry _createOverlayEntry(
    BuildContext context,
    String message,
    SnackBarType type,
  ) {
    final color = type == SnackBarType.success
        ? AppColors.success
        : type == SnackBarType.error
        ? AppColors.error
        : AppColors.primary;

    final icon = type == SnackBarType.success
        ? Icons.check_circle_outline
        : type == SnackBarType.error
        ? Icons.error_outline
        : Icons.info_outline;

    return OverlayEntry(
      builder: (context) => Positioned(
        top: MediaQuery.of(context).padding.top + 20.h,
        left: 20.w,
        right: 20.w,
        child: Material(
          color: Colors.transparent,
          child: _SnackBarWidget(
            message: message,
            color: color,
            icon: icon,
            onDismiss: () {
              _hide();
            },
          ),
        ),
      ),
    );
  }
}

class _SnackBarWidget extends StatefulWidget {
  final String message;
  final Color color;
  final IconData icon;
  final VoidCallback onDismiss;

  const _SnackBarWidget({
    required this.message,
    required this.color,
    required this.icon,
    required this.onDismiss,
  });

  @override
  State<_SnackBarWidget> createState() => _SnackBarWidgetState();
}

class _SnackBarWidgetState extends State<_SnackBarWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            color: Color.lerp(
              widget.color,
              Colors.black,
              0.1,
            )!.withOpacity(0.95),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: Colors.white.withOpacity(0.2),
              width: 1.w,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 12.r,
                offset: Offset(0, 6.h),
              ),
            ],
          ),
          child: Row(
            children: [
              Icon(widget.icon, color: Colors.white, size: 22.sp),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  widget.message,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              InkWell(
                onTap: widget.onDismiss,
                child: Icon(
                  Icons.close,
                  color: Colors.white.withOpacity(0.7),
                  size: 18.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
