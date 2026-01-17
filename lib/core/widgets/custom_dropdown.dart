import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/colors.dart';
import '../constants/sizes.dart';

class CustomDropdown extends StatelessWidget {
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  final String? hint;

  const CustomDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Sizes.paddingMedium,
        vertical: Sizes.paddingSmall * 0.5,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(Sizes.borderRadiusMedium),
        border: Border.all(
          color: AppColors.textPrimary.withValues(alpha: 0.2),
          width: 1.w,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,

              child: Text(
                item,
                style: TextStyle(
                  fontSize: Sizes.fontSizeSubtitle,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                  letterSpacing: 0.3,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
          hint: hint != null ? Text(hint!) : null,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.textSecondary,
            size: Sizes.iconSize,
          ),
          dropdownColor: AppColors.cardBackground,
          style: TextStyle(
            fontSize: Sizes.fontSizeSubtitle,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          isExpanded: true,
        ),
      ),
    );
  }
}
