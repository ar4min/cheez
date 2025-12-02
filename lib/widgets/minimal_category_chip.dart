import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../models/poi_category.dart';

class MinimalCategoryChip extends StatelessWidget {
  final PoiCategory? category;
  final bool isSelected;
  final Function(bool) onSelected;

  const MinimalCategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onSelected,
  });

  static Widget all({
    required bool isSelected,
    required Function(bool) onSelected,
  }) {
    return _MinimalCategoryChipBase(
      label: 'همه',
      icon: Icons.apps,
      isSelected: isSelected,
      onSelected: onSelected,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (category == null) {
      return all(isSelected: isSelected, onSelected: onSelected);
    }

    return _MinimalCategoryChipBase(
      label: category!.name,
      icon: category!.icon,
      isSelected: isSelected,
      onSelected: onSelected,
    );
  }
}

class _MinimalCategoryChipBase extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Function(bool) onSelected;

  const _MinimalCategoryChipBase({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onSelected(!isSelected),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingMd,
          vertical: AppTheme.spacingXs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? AppColors.white : AppColors.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTheme.labelLarge.copyWith(
                color: isSelected ? AppColors.white : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}