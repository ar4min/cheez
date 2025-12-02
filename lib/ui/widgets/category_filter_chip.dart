import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../models/poi_category.dart';

class CategoryFilterChip extends StatelessWidget {
  final PoiCategory? category;
  final bool isSelected;
  final VoidCallback onTap;

  const CategoryFilterChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isAll = category == null;
    final color = isAll ? AppColors.primary : category!.color;
    final name = isAll ? 'همه' : category!.name;
    final icon = isAll ? Icons.grid_view : category!.icon;

    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Text(name),
          ],
        ),
        onSelected: (_) => onTap(),
        backgroundColor: color.withOpacity(0.1),
        selectedColor: color,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : color,
          fontWeight: FontWeight.w500,
        ),
        side: BorderSide(
          color: isSelected ? color : color.withOpacity(0.3),
        ),
        showCheckmark: false,
      ),
    );
  }
}
