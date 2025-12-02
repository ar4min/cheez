import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_strings.dart';

enum PoiCategory {
  cinema,
  cafe,
  restaurant,
  park,
  viewpoint,
  other,
}

extension PoiCategoryExtension on PoiCategory {
  String get name {
    switch (this) {
      case PoiCategory.cinema:
        return AppStrings.cinema;
      case PoiCategory.cafe:
        return AppStrings.cafe;
      case PoiCategory.restaurant:
        return AppStrings.restaurant;
      case PoiCategory.park:
        return AppStrings.park;
      case PoiCategory.viewpoint:
        return AppStrings.viewpoint;
      case PoiCategory.other:
        return AppStrings.other;
    }
  }

  String toPersianString() {
    return name;
  }

  Color get color {
    switch (this) {
      case PoiCategory.cinema:
        return AppColors.cinema;
      case PoiCategory.cafe:
        return AppColors.cafe;
      case PoiCategory.restaurant:
        return AppColors.restaurant;
      case PoiCategory.park:
        return AppColors.park;
      case PoiCategory.viewpoint:
        return AppColors.viewpoint;
      case PoiCategory.other:
        return AppColors.other;
    }
  }

  IconData get icon {
    switch (this) {
      case PoiCategory.cinema:
        return Icons.movie;
      case PoiCategory.cafe:
        return Icons.coffee;
      case PoiCategory.restaurant:
        return Icons.restaurant;
      case PoiCategory.park:
        return Icons.park;
      case PoiCategory.viewpoint:
        return Icons.landscape;
      case PoiCategory.other:
        return Icons.place;
    }
  }
}
