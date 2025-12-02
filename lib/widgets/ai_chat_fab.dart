import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../constants/app_colors.dart';
import '../constants/app_theme.dart';
import '../ui/screens/ai_chat_screen.dart';
import 'animated_page_route.dart';
import 'custom_toast.dart';

/// ویجت شناور چت هوش مصنوعی - طراحی زیبا و حرفه‌ای
class AiChatFab extends StatefulWidget {
  final double? userLatitude;
  final double? userLongitude;

  const AiChatFab({
    super.key,
    required this.userLatitude,
    required this.userLongitude,
  });

  @override
  State<AiChatFab> createState() => _AiChatFabState();
}

class _AiChatFabState extends State<AiChatFab> with TickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _expandAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    // انیمیشن باز/بسته شدن
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
    _rotateAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    // انیمیشن ضربان (برای جلب توجه)
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _openChat() {
    if (widget.userLatitude != null && widget.userLongitude != null) {
      Navigator.of(context).push(
        AnimatedPageRoute(
          child: AiChatScreen(
            userLatitude: widget.userLatitude!,
            userLongitude: widget.userLongitude!,
          ),
        ),
      );
    } else {
      CustomToast.show(
        context,
        message: 'در حال دریافت موقعیت شما...',
        type: ToastType.info,
        duration: const Duration(seconds: 2),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Transparent overlay to close widget when tapping outside
        if (_isExpanded)
          Positioned.fill(
            child: GestureDetector(
              onTap: _toggleExpand,
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),
        // The actual widget
        Positioned(
          left: 0,
          top: MediaQuery.of(context).size.height / 2 - 32,
          child: AnimatedBuilder(
            animation: Listenable.merge([_expandAnimation, _pulseAnimation]),
            builder: (context, child) {
              return GestureDetector(
                onTap: _isExpanded ? _openChat : _toggleExpand,
            child: Container(
              height: 64,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.secondary,
                    AppColors.secondary.withOpacity(0.85),
                    AppColors.primary.withOpacity(0.9),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withOpacity(0.5),
                    blurRadius: 20,
                    spreadRadius: _isExpanded ? 0 : (_pulseAnimation.value - 1) * 10,
                    offset: const Offset(4, 0),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // آیکون اصلی با انیمیشن
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // دایره پس‌زمینه درخشان
                        if (!_isExpanded)
                          ScaleTransition(
                            scale: _pulseAnimation,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withOpacity(0.2),
                              ),
                            ),
                          ),
                        // آیکون اصلی با چرخش
                        AnimatedBuilder(
                          animation: _rotateAnimation,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle: _rotateAnimation.value * math.pi / 4,
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.white.withOpacity(0.15),
                                ),
                                child: const Icon(
                                  Icons.psychology_outlined,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            );
                          },
                        ),
                        // ذرات درخشان اطراف
                        if (!_isExpanded)
                          ...List.generate(3, (index) {
                            return AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, child) {
                                final angle = (index * 120 * math.pi / 180) +
                                             (_pulseController.value * 2 * math.pi);
                                final radius = 20.0;
                                return Positioned(
                                  left: 32 + radius * math.cos(angle) - 3,
                                  top: 32 + radius * math.sin(angle) - 3,
                                  child: Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.8),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.white.withOpacity(0.5),
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            );
                          }),
                      ],
                    ),
                  ),
                  // متن توضیحی با انیمیشن
                  SizeTransition(
                    sizeFactor: _expandAnimation,
                    axis: Axis.horizontal,
                    axisAlignment: -1,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8, left: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'جستجوی توصیفی',
                            style: AppTheme.bodyMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: 0.5,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withOpacity(0.2),
                                  offset: const Offset(0, 1),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
        ),
      ],
    );
  }
}
