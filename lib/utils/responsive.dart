import 'package:flutter/material.dart';

class ResponsiveUtils {
  final BuildContext context;

  ResponsiveUtils(this.context);

  /// Get screen width
  double get screenWidth => MediaQuery.of(context).size.width;

  /// Get screen height
  double get screenHeight => MediaQuery.of(context).size.height;

  /// Check if device is mobile (width < 600)
  bool get isMobile => screenWidth < 600;

  /// Check if device is tablet (600 <= width < 900)
  bool get isTablet => screenWidth >= 600 && screenWidth < 900;

  /// Check if device is desktop (width >= 900)
  bool get isDesktop => screenWidth >= 900;

  /// Get responsive width percentage (0.0 to 1.0)
  double width(double percentage) => screenWidth * percentage;

  /// Get responsive height percentage (0.0 to 1.0)
  double height(double percentage) => screenHeight * percentage;

  /// Get responsive font size based on screen width
  double fontSize(double baseSize) {
    if (isTablet) return baseSize * 1.2;
    if (isDesktop) return baseSize * 1.4;
    return baseSize;
  }

  /// Get responsive padding
  double padding(double basePadding) {
    if (isTablet) return basePadding * 1.3;
    if (isDesktop) return basePadding * 1.5;
    return basePadding;
  }

  /// Get card width for suggestion cards
  double get suggestionCardWidth {
    if (isTablet) return width(0.4); // 40% of screen width
    if (isDesktop) return 320;
    return width(0.75); // 75% of screen width on mobile
  }

  /// Get card height for suggestion cards
  double get suggestionCardHeight {
    if (isTablet) return 280;
    if (isDesktop) return 320;
    return 240;
  }

  /// Get image height for suggestion cards
  double get suggestionCardImageHeight {
    if (isTablet) return 160;
    if (isDesktop) return 180;
    return 120;
  }

  /// Get number of grid columns
  int get gridColumns {
    if (isDesktop) return 4;
    if (isTablet) return 3;
    return 2;
  }
}

/// Extension to make it easier to use
extension ResponsiveExtension on BuildContext {
  ResponsiveUtils get responsive => ResponsiveUtils(this);
}
