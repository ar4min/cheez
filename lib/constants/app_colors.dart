import 'package:flutter/material.dart';

/// Minimal Design System - Instagram-like Color Palette
class AppColors {
  // ============ PRIMARY COLOR (Single Accent) ============
  static const Color primary = Color(0xFF0095F6); // Instagram Blue
  static const Color primaryLight = Color(0xFF4FC3F7);
  static const Color primaryDark = Color(0xFF0072C3);
  static const Color secondary = Color(0xFF0095F6); // Same as primary for minimal design

  // ============ NEUTRAL COLORS (Main Palette) ============
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFAFAFA); // Light gray background
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFFFFFF); // White cards

  // ============ TEXT COLORS ============
  static const Color textPrimary = Color(0xFF262626); // Almost black
  static const Color textSecondary = Color(0xFF8E8E8E); // Gray
  static const Color textTertiary = Color(0xFFC7C7C7); // Light gray
  static const Color textHint = Color(0xFFBDBDBD); // Hint text

  // ============ BORDERS & DIVIDERS ============
  static const Color border = Color(0xFFDBDBDB);
  static const Color divider = Color(0xFFEFEFEF);

  // ============ STATUS COLORS (Minimal) ============
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFED4956); // Instagram red
  static const Color warning = Color(0xFFFFA726);
  static const Color info = primary;

  // ============ CATEGORY COLORS (Muted) ============
  static const Color cinema = Color(0xFF8E8E8E);
  static const Color cafe = Color(0xFF8E8E8E);
  static const Color restaurant = Color(0xFF8E8E8E);
  static const Color park = Color(0xFF8E8E8E);
  static const Color viewpoint = Color(0xFF8E8E8E);
  static const Color other = Color(0xFF8E8E8E);

  // ============ SHADOWS (Subtle) ============
  static const Color shadowLight = Color(0x0A000000); // 4% black
  static const Color shadowMedium = Color(0x0F000000); // 6% black
  static const Color shadowDark = Color(0x1A000000); // 10% black

  // ============ DARK MODE ============
  static const Color backgroundDark = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF121212);
  static const Color surfaceVariantDark = Color(0xFF1E1E1E);
  static const Color cardBackgroundDark = Color(0xFF121212);
  static const Color textPrimaryDark = Color(0xFFFAFAFA);
  static const Color textSecondaryDark = Color(0xFFA8A8A8);
  static const Color borderDark = Color(0xFF262626);

  // ============ NO GRADIENTS - Keep it simple ============
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primary],
  );

  static const LinearGradient neutralGradient = LinearGradient(
    colors: [background, white],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ============ HELPER METHODS ============
  static Color getCategoryColor(String category) {
    // All categories use the same subtle gray
    return textSecondary;
  }

  static Color getCategoryColorLight(String category) {
    return surfaceVariant;
  }
}