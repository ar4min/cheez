import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';

/// Modern Gradient Button with Icon Support
class ModernButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final Gradient? gradient;
  final Color? backgroundColor;
  final Color? textColor;
  final double? height;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;

  const ModernButton({
    super.key,
    required this.text,
    this.onPressed,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = true,
    this.gradient,
    this.backgroundColor,
    this.textColor,
    this.height,
    this.borderRadius,
    this.padding,
  });

  /// Primary gradient button
  factory ModernButton.primary({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
  }) {
    return ModernButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      gradient: AppColors.primaryGradient,
      textColor: Colors.white,
    );
  }

  /// Secondary gradient button
  factory ModernButton.secondary({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
  }) {
    return ModernButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      gradient: AppColors.secondaryGradient,
      textColor: Colors.white,
    );
  }

  /// Accent gradient button
  factory ModernButton.accent({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
  }) {
    return ModernButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      gradient: AppColors.accentGradient,
      textColor: Colors.white,
    );
  }

  /// Outlined button
  factory ModernButton.outlined({
    required String text,
    required VoidCallback? onPressed,
    IconData? icon,
    bool isLoading = false,
    bool isFullWidth = true,
  }) {
    return ModernButton(
      text: text,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      isFullWidth: isFullWidth,
      backgroundColor: Colors.transparent,
      textColor: AppColors.primary,
    );
  }

  @override
  State<ModernButton> createState() => _ModernButtonState();
}

class _ModernButtonState extends State<ModernButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 100),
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

  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _isPressed = true);
      _controller.forward();
    }
  }

  void _onTapUp(TapUpDetails details) {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  void _onTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = widget.onPressed == null || widget.isLoading;

    Widget buttonContent = widget.isLoading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 20,
                  color: widget.textColor ?? Colors.white,
                ),
                const SizedBox(width: 8),
              ],
              Text(
                widget.text,
                style: AppTheme.titleMedium.copyWith(
                  color: widget.textColor ?? Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );

    Widget button = Container(
      height: widget.height ?? 56,
      width: widget.isFullWidth ? double.infinity : null,
      padding: widget.padding ??
          const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        gradient: !isDisabled ? widget.gradient : null,
        color: isDisabled
            ? AppColors.border
            : (widget.backgroundColor ?? Colors.transparent),
        borderRadius: BorderRadius.circular(
          widget.borderRadius ?? AppTheme.radiusMd,
        ),
        border: widget.backgroundColor == Colors.transparent
            ? Border.all(
                color: isDisabled ? AppColors.border : AppColors.primary,
                width: 2,
              )
            : null,
        boxShadow: !isDisabled && widget.gradient != null
            ? AppTheme.shadowGlow
            : null,
      ),
      child: Center(child: buttonContent),
    );

    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      onTap: widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: button,
      ),
    );
  }
}
