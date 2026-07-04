import 'package:dream_catchers_duseca/features/auth/signup/presentation/widgets/section_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/appcolors.dart';

class GenderDropdown extends StatelessWidget {
  final bool isExpanded;
  final String selectedValue;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onValueSelected;

  // Exact list values gathered from image_735c28.png
  final List<String> options = const [
    "Androsexual",
    "Asexual",
    "Bi-curious",
    "Bisexual",
    "Demisexual",
    "Flexisexual",
    "Fluid",
    "Heteroflexible",
    "Homoflexible",
    "Pansexual",
    "Polysexual",
    "Questioning",
    "Skoliosexual",
    "Others"
  ];

  const GenderDropdown({
    super.key,
    required this.isExpanded,
    required this.selectedValue,
    required this.onToggleExpand,
    required this.onValueSelected,
  });

  @override
  Widget build(BuildContext context) {
    // Determine if any sub-option within the dropdown is currently active
    final bool isSubOptionSelected = options.contains(selectedValue);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Trigger Tile (Matches the 'Others >' block in image_72f364.png)
        SelectionTile(
          text: isSubOptionSelected ? selectedValue : "Others",
          isSelected: isSubOptionSelected && !isExpanded,
          showChevron: !isExpanded && !isSubOptionSelected,
          onTap: onToggleExpand,
        ),

        // Animated expansion block containing list elements from image_735c28.png
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Padding(
            padding: EdgeInsets.only(top: 8.h, left: 8.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Others",
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                SizedBox(height: 16.h),
                ...options.map((option) {
                  return SelectionTile(
                    text: option,
                    isSelected: selectedValue == option,
                    onTap: () => onValueSelected(option),
                  );
                }),
              ],
            ),
          ),
          crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 250),
        ),
      ],
    );
  }
}