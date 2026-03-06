import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../theme/app_colors.dart';

class CategoryChips extends StatelessWidget {
  final String? selectedCategory;
  final ValueChanged<String?> onSelected;
  final bool includeAll;

  const CategoryChips({
    super.key,
    this.selectedCategory,
    required this.onSelected,
    this.includeAll = false,
  });

  @override
  Widget build(BuildContext context) {
    final categories = includeAll
        ? ['Tất cả', ...AppConstants.categories]
        : AppConstants.categories;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((cat) {
        final isAll = cat == 'Tất cả';
        final isSelected = isAll
            ? selectedCategory == null
            : selectedCategory == cat;
        final color = isAll ? AppColors.gold : AppColors.getCategoryColor(cat);

        return AnimatedScale(
          scale: isSelected ? 1.05 : 1.0,
          duration: const Duration(milliseconds: 200),
          child: FilterChip(
            label: Text(cat),
            selected: isSelected,
            onSelected: (_) => onSelected(isAll ? null : cat),
            avatar: !isAll
                ? Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  )
                : null,
            labelStyle: TextStyle(
              color: isSelected ? AppColors.navyDark : color,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              fontSize: 13,
            ),
            backgroundColor: color.withValues(alpha: 0.1),
            selectedColor: color.withValues(alpha: 0.3),
            checkmarkColor: AppColors.navyDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                color: isSelected ? color : color.withValues(alpha: 0.3),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
