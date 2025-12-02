import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math' as math;
import '../../constants/app_colors.dart';

/// صفحه اسپلش با انیمیشن آیکون‌های شناور مرتبط با مکان
class SplashScreen extends StatefulWidget {
  final Widget nextScreen;

  const SplashScreen({
    super.key,
    required this.nextScreen,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _floatingController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  final List<FloatingIcon> _floatingIcons = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();

    // تنظیم Status Bar برای اسپلش
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Color(0xFF1a237e),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    // انیمیشن اصلی
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.9, curve: Curves.elasticOut),
      ),
    );

    // انیمیشن آیکون‌های شناور
    _floatingController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    )..repeat();

    // ایجاد آیکون‌های شناور
    _createFloatingIcons();

    // شروع انیمیشن
    _mainController.forward();

    // انتقال به صفحه بعدی بعد از 3 ثانیه
    Timer(const Duration(milliseconds: 3000), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                widget.nextScreen,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      }
    });
  }

  void _createFloatingIcons() {
    // آیکون‌های مرتبط با مکان و نقشه
    final icons = [
      Icons.location_on,
      Icons.place,
      Icons.map,
      Icons.restaurant,
      Icons.local_cafe,
      Icons.movie,
      Icons.park,
      Icons.terrain,
      Icons.explore,
      Icons.navigation,
      Icons.near_me,
      Icons.pin_drop,
    ];

    // ایجاد 25 آیکون با موقعیت، اندازه و سرعت تصادفی
    for (int i = 0; i < 25; i++) {
      _floatingIcons.add(FloatingIcon(
        icon: icons[_random.nextInt(icons.length)],
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        size: 20 + _random.nextDouble() * 25,
        speed: 0.4 + _random.nextDouble() * 0.6,
        color: _getIconColor(),
        delay: _random.nextDouble() * 0.5,
        rotation: _random.nextDouble() * math.pi * 2,
      ));
    }
  }

  Color _getIconColor() {
    final colors = [
      const Color(0xFF4FC3F7).withOpacity(0.4), // آبی روشن
      const Color(0xFF9575CD).withOpacity(0.4), // بنفش
      const Color(0xFF64B5F6).withOpacity(0.4), // آبی
      const Color(0xFF7986CB).withOpacity(0.4), // آبی-بنفش
      const Color(0xFF4DD0E1).withOpacity(0.4), // آبی مایل به سبز
      Colors.white.withOpacity(0.3), // سفید
    ];
    return colors[_random.nextInt(colors.length)];
  }

  @override
  void dispose() {
    _mainController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1a237e), // آبی تیره
              Color(0xFF0d47a1), // آبی
              Color(0xFF01579b), // آبی روشن‌تر
            ],
          ),
        ),
        child: Stack(
          children: [
            // آیکون‌های شناور
            AnimatedBuilder(
              animation: _floatingController,
              builder: (context, child) {
                return Stack(
                  children: _floatingIcons.map((floatingIcon) {
                    final progress = ((_floatingController.value + floatingIcon.delay) % 1.0);

                    // موقعیت Y - حرکت از پایین به بالا
                    final y = MediaQuery.of(context).size.height * (1.2 - progress * 1.4);

                    // موقعیت X - حرکت موجی
                    final x = MediaQuery.of(context).size.width * floatingIcon.x +
                              math.sin(progress * 3 * math.pi) * 40;

                    // چرخش آرام
                    final rotation = floatingIcon.rotation + progress * math.pi * 2;

                    // محو شدن در بالا و پایین
                    final opacity = (progress > 0.1 && progress < 0.9)
                        ? floatingIcon.color.opacity
                        : floatingIcon.color.opacity * (progress > 0.9 ? (1 - progress) * 10 : progress * 10);

                    return Positioned(
                      left: x,
                      top: y,
                      child: Transform.rotate(
                        angle: rotation,
                        child: Icon(
                          floatingIcon.icon,
                          size: floatingIcon.size,
                          color: floatingIcon.color.withOpacity(opacity),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            // محتوای اصلی
            SafeArea(
              child: Center(
                child: AnimatedBuilder(
                  animation: _mainController,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _fadeAnimation.value,
                      child: Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // لوگو
                            Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    blurRadius: 30,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.near_me_rounded,
                                size: 60,
                                color: Color(0xFF1a237e),
                              ),
                            ),

                            const SizedBox(height: 32),

                            // نام اپلیکیشن
                            const Text(
                              'نزدیکا',
                              style: TextStyle(
                                fontSize: 48,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: 2,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    offset: Offset(0, 4),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            // توضیح
                            Text(
                              'کشف مکان‌های نزدیک',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: Colors.white.withOpacity(0.9),
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// مدل آیکون شناور
class FloatingIcon {
  final IconData icon;
  final double x;
  final double y;
  final double size;
  final double speed;
  final Color color;
  final double delay;
  final double rotation;

  FloatingIcon({
    required this.icon,
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.color,
    required this.delay,
    required this.rotation,
  });
}
