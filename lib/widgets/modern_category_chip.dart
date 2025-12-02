import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../models/poi_category.dart';

/// Modern Category Filter Chip with Gradient and Animation
class ModernCategoryChip extends StatefulWidget {
  final PoiCategory category;
  final bool isSelected;
  final ValueChanged<bool> onSelected;
  final bool showAll;

  const ModernCategoryChip({
    super.key,
    required this.category,
    required this.isSelected,
    required this.onSelected,
    this.showAll = false,
  });

  /// Special constructor for "All" chip
  factory ModernCategoryChip.all({
    required bool isSelected,
    required ValueChanged<bool> onSelected,
  }) {
    return ModernCategoryChip(
      category: PoiCategory.other,
      isSelected: isSelected,
      onSelected: onSelected,
      showAll: true,
    );
  }

  @override
  State<ModernCategoryChip> createState() => _ModernCategoryChipState();
}

class _ModernCategoryChipState extends State<ModernCategoryChip>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  IconData _getCategoryIcon() {
    if (widget.showAll) return Icons.apps_rounded;

    switch (widget.category) {
      case PoiCategory.cinema:
        return Icons.movie_rounded;
      case PoiCategory.cafe:
        return Icons.coffee_rounded;
      case PoiCategory.restaurant:
        return Icons.restaurant_rounded;
      case PoiCategory.park:
        return Icons.park_rounded;
      case PoiCategory.viewpoint:
        return Icons.landscape_rounded;
      case PoiCategory.other:
        return Icons.place_rounded;
    }
  }

  Color _getCategoryColor() {
    if (widget.showAll) return AppColors.primary;
    return AppColors.getCategoryColor(widget.category.toPersianString());
  }

  String _getCategoryLabel() {
    if (widget.showAll) return 'همه';
    return widget.category.toPersianString();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onSelected(!widget.isSelected);
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            gradient: widget.isSelected
                ? LinearGradient(
                    colors: [
                      _getCategoryColor(),
                      _getCategoryColor().withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: widget.isSelected ? null : AppColors.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
            border: widget.isSelected
                ? null
                : Border.all(
                    color: AppColors.border,
                    width: 1.5,
                  ),
            boxShadow: widget.isSelected
                ? [
                    BoxShadow(
                      color: _getCategoryColor().withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : AppTheme.shadowSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _getCategoryIcon(),
                size: 18,
                color: widget.isSelected ? Colors.white : _getCategoryColor(),
              ),
              const SizedBox(width: 6),
              Text(
                _getCategoryLabel(),
                style: AppTheme.labelLarge.copyWith(
                  color: widget.isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}