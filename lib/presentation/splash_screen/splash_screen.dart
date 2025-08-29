import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/image_constant.dart';
import 'dart:math';
import '../../core/theme/theme_helper.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _rotationAnimation = Tween<double>(begin: -0.05, end: 0.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _controller.forward();
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _controller.repeat(reverse: true);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setEnabledSystemUIMode(
        SystemUiMode.manual, overlays: SystemUiOverlay.values);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Custom painted background
          CustomPaint(
            size: size,
            painter: BackgroundPainter(),
          ),

          // Animated floating bubbles
          ...List.generate(7, (index) {
            final random = Random(index);
            final double sizeFactor = 30 + random.nextDouble() * 60;
            final double top = random.nextDouble() * size.height;
            final double left = random.nextDouble() * size.width;

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Positioned(
                  top: top + 20 * sin((_controller.value + index) * pi),
                  left: left,
                  child: Container(
                    width: sizeFactor,
                    height: sizeFactor,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: index.isEven
                          ? appTheme.softLavender.withValues(alpha: 0.2)
                          : appTheme.primaryPurple.withValues(alpha: 0.1),
                    ),
                  ),
                );
              },
            );
          }),

          // Animated sparkles
          ...List.generate(10, (index) {
            final random = Random(index + 100);
            final double sizeFactor = 4 + random.nextDouble() * 3;
            final double top = random.nextDouble() * size.height;
            final double left = random.nextDouble() * size.width;

            return AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Positioned(
                  top: top +
                      5 * sin((_controller.value * 2 + index) * pi),
                  left: left,
                  child: Container(
                    width: sizeFactor,
                    height: sizeFactor,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white70,
                    ),
                  ),
                );
              },
            );
          }),

          // Animated logo with text
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Transform.rotate(
                      angle: _rotationAnimation.value,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Hero(
                            tag: 'app-logo',
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: appTheme.primaryPurple.withValues(alpha: 0.5),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Image.asset(
                                ImageConstant.logo,
                                width: 160,
                                height: 160,
                                gaplessPlayback: true,
                                errorBuilder: (context, error, stackTrace) {
                                  debugPrint('Error loading splash image: $error');
                                  return const Icon(Icons.error);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Custom Painter for background design
class BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = appTheme.primaryPurple.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.25, size.height * 0.75,
        size.width * 0.5, size.height * 0.85);
    path.quadraticBezierTo(size.width * 0.75, size.height * 0.95,
        size.width, size.height * 0.8);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}