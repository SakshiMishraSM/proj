import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'model/model.dart';

class EnhancedPatternPainter extends CustomPainter {
  final String patternType;
  final double opacity;
  final Color color;

  EnhancedPatternPainter(
    this.patternType, {
    this.opacity = 0.1,
    this.color = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (patternType == 'none') return;

    final paint =
        Paint()
          ..color = color.withOpacity(opacity)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke
          ..isAntiAlias = true; // For smoother lines

    switch (patternType) {
      case 'dots':
        _drawEnhancedDots(canvas, size, paint);
        break;
      case 'lines':
        _drawEnhancedLines(canvas, size, paint);
        break;
      case 'grid':
        _drawEnhancedGrid(canvas, size, paint);
        break;
      case 'diagonal':
        _drawEnhancedDiagonal(canvas, size, paint);
        break;
    }
  }

  void _drawEnhancedDots(Canvas canvas, Size size, Paint paint) {
    paint.style = PaintingStyle.fill;
    const spacing = 20.0;
    const radius = 1.5;

    for (double x = radius; x < size.width; x += spacing) {
      for (double y = radius; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  void _drawEnhancedLines(Canvas canvas, Size size, Paint paint) {
    const spacing = 15.0;

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawEnhancedGrid(Canvas canvas, Size size, Paint paint) {
    const spacing = 25.0;

    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawEnhancedDiagonal(Canvas canvas, Size size, Paint paint) {
    const spacing = 30.0; // Increased spacing to reduce coverage
    paint.strokeWidth = 0.5; // Thinner lines

    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! EnhancedPatternPainter ||
        (oldDelegate as EnhancedPatternPainter).patternType != patternType ||
        (oldDelegate as EnhancedPatternPainter).opacity != opacity ||
        (oldDelegate as EnhancedPatternPainter).color != color;
  }
}

class EnhancedManipulationGridPainter extends CustomPainter {
  final Color primaryColor;
  final double scale;

  EnhancedManipulationGridPainter({
    required this.primaryColor,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = primaryColor.withOpacity(0.3)
          ..strokeWidth = 0.5
          ..style = PaintingStyle.stroke;

    final gridLines = scale > 1.5 ? 9 : 4; // More grid lines when zoomed in

    for (int i = 1; i < gridLines; i++) {
      final x = size.width * i / gridLines;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (int i = 1; i < gridLines; i++) {
      final y = size.height * i / gridLines;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final centerPaint =
        Paint()
          ..color = primaryColor.withOpacity(0.5)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawLine(
      Offset(center.dx - 10, center.dy),
      Offset(center.dx + 10, center.dy),
      centerPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - 10),
      Offset(center.dx, center.dy + 10),
      centerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class EffectsPainter extends CustomPainter {
  final List<EffectItem> activeEffects;
  EffectsPainter(this.activeEffects);

  @override
  void paint(Canvas canvas, Size size) {
    for (final effect in activeEffects) {
      final paint =
          Paint()..color = Colors.white.withOpacity(effect.intensity * 0.3);
      switch (effect.type) {
        case 'glitch':
          _drawGlitchEffect(canvas, size, paint);
          break;
        case 'vhs':
          _drawVHSEffect(canvas, size, paint);
          break;
        case 'sparkle':
          _drawSparkleEffect(canvas, size, paint);
          break;
      }
    }
  }

  void _drawGlitchEffect(Canvas canvas, Size size, Paint paint) {
    for (int i = 0; i < 10; i++) {
      final y = (size.height / 10) * i;
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 2), paint);
    }
  }

  void _drawVHSEffect(Canvas canvas, Size size, Paint paint) {
    paint.color = Colors.red.withOpacity(0.1);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _drawSparkleEffect(Canvas canvas, Size size, Paint paint) {
    final random = math.Random();
    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 1, paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

class TrianglePainter extends CustomPainter {
  final Color color;
  TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class CropGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..strokeWidth = 1;

    for (int i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;

      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);

      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class NyotaGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.4)
          ..strokeWidth = 0.5;

    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(2 * size.width / 3, 0),
      Offset(2 * size.width / 3, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );
    canvas.drawLine(
      Offset(0, 2 * size.height / 3),
      Offset(size.width, 2 * size.height / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NyotaGridOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..strokeWidth = 1.0;

    final thirdWidth = size.width / 3;
    final thirdHeight = size.height / 3;

    canvas.drawLine(
      Offset(thirdWidth, 0),
      Offset(thirdWidth, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(thirdWidth * 2, 0),
      Offset(thirdWidth * 2, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(0, thirdHeight),
      Offset(size.width, thirdHeight),
      paint,
    );
    canvas.drawLine(
      Offset(0, thirdHeight * 2),
      Offset(size.width, thirdHeight * 2),
      paint,
    );

    final centerPaint =
        Paint()
          ..color = const Color(0xFFFF6B35).withOpacity(0.8)
          ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      3.0,
      centerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class NyotaManipulationGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = const Color(0xFFFF6B35).withOpacity(0.6)
          ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      paint,
    );

    final cornerSize = 15.0;
    final corners = [
      Offset(0, 0),
      Offset(size.width - cornerSize, 0),
      Offset(0, size.height - cornerSize),
      Offset(size.width - cornerSize, size.height - cornerSize),
    ];

    for (final corner in corners) {
      canvas.drawRect(
        Rect.fromLTWH(corner.dx, corner.dy, cornerSize, cornerSize),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class NyotaCropGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..strokeWidth = 1.0;

    final thirdWidth = size.width / 3;
    final thirdHeight = size.height / 3;

    canvas.drawLine(
      Offset(thirdWidth, 0),
      Offset(thirdWidth, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(thirdWidth * 2, 0),
      Offset(thirdWidth * 2, size.height),
      paint,
    );

    canvas.drawLine(
      Offset(0, thirdHeight),
      Offset(size.width, thirdHeight),
      paint,
    );
    canvas.drawLine(
      Offset(0, thirdHeight * 2),
      Offset(size.width, thirdHeight * 2),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class ImageManipulationGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.4)
          ..strokeWidth = 0.5;

    final step = 20.0;

    for (double i = step; i < size.width; i += step) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), paint);
    }

    for (double i = step; i < size.height; i += step) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paint);
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class SketchFramePainter extends CustomPainter {
  final Color color;
  final double strokeWidth;

  SketchFramePainter({required this.color, required this.strokeWidth});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

    final path = Path();

    const sketchy = 2.0;

    path.moveTo(sketchy, sketchy);
    path.lineTo(size.width - sketchy * 2, sketchy * 1.5);
    path.lineTo(size.width - sketchy, sketchy);

    path.lineTo(size.width - sketchy * 0.5, size.height - sketchy * 2);
    path.lineTo(size.width - sketchy, size.height - sketchy);

    path.lineTo(sketchy * 2, size.height - sketchy * 0.5);
    path.lineTo(sketchy, size.height - sketchy);

    path.lineTo(sketchy * 1.5, sketchy * 2);
    path.close();

    canvas.drawPath(path, paint);

    final detailPaint =
        Paint()
          ..color = color.withOpacity(0.3)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(0, 0), Offset(10, 10), detailPaint);
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(size.width - 10, 10),
      detailPaint,
    );
    canvas.drawLine(
      Offset(0, size.height),
      Offset(10, size.height - 10),
      detailPaint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - 10, size.height - 10),
      detailPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class EnhancedEffectsPainter extends CustomPainter {
  final List<EffectItem> activeEffects;
  final Size canvasSize;

  EnhancedEffectsPainter(this.activeEffects, {required this.canvasSize});

  @override
  void paint(Canvas canvas, Size size) {
    for (final effect in activeEffects) {
      _paintEffect(canvas, size, effect);
    }
  }

  void _paintEffect(Canvas canvas, Size size, EffectItem effect) {
    switch (effect.type) {
      case 'glitch':
        _paintGlitchEffect(canvas, size, effect.intensity);
        break;
      case 'blur':
        _paintBlurEffect(canvas, size, effect.intensity);
        break;
      case 'shadow':
        _paintShadowEffect(canvas, size, effect.intensity);
        break;
      case 'vhs':
        _paintVHSEffect(canvas, size, effect.intensity);
        break;
      case 'sparkle':
        _paintSparkleEffect(canvas, size, effect.intensity);
        break;
      case 'mirror':
        _paintMirrorEffect(canvas, size, effect.intensity);
        break;
      case 'drip':
        _paintDripEffect(canvas, size, effect.intensity);
        break;
    }
  }

  void _paintGlitchEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();
    final random = math.Random(42); // Fixed seed for consistent glitch

    final redPaint =
        Paint()
          ..colorFilter = const ColorFilter.matrix([
            1,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0.3,
            0,
          ])
          ..blendMode = BlendMode.screen;

    final bluePaint =
        Paint()
          ..colorFilter = const ColorFilter.matrix([
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
            0,
            0,
            0,
            0,
            0.3,
            0,
          ])
          ..blendMode = BlendMode.screen;

    final offset = intensity * 5;
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), redPaint);
    canvas.translate(-offset, 0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
    canvas.restore();

    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), bluePaint);
    canvas.translate(offset, 0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
    canvas.restore();

    paint.color = Colors.white.withOpacity(intensity * 0.3);
    paint.strokeWidth = 2.0;

    for (int i = 0; i < (intensity * 20).round(); i++) {
      final y = random.nextDouble() * size.height;
      final x1 = random.nextDouble() * size.width * 0.2;
      final x2 = size.width - (random.nextDouble() * size.width * 0.2);

      final displacement = (random.nextDouble() - 0.5) * intensity * 30;

      canvas.drawLine(
        Offset(x1 + displacement, y),
        Offset(x2 + displacement, y),
        paint,
      );
    }

    paint.color = Colors.black.withOpacity(intensity * 0.1);
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    paint.color = Colors.cyan.withOpacity(intensity * 0.2);
    for (int i = 0; i < (intensity * 5).round(); i++) {
      final rect = Rect.fromLTWH(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
        random.nextDouble() * 100 + 20,
        random.nextDouble() * 20 + 5,
      );
      canvas.drawRect(rect, paint);
    }
  }

  void _paintBlurEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();

    paint.color = Colors.white.withOpacity(intensity * 0.1);
    paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, intensity * 10);

    final random = math.Random(123);
    for (int i = 0; i < 50; i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final radius = random.nextDouble() * intensity * 30 + 10;

      canvas.drawCircle(center, radius, paint);
    }

    paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, intensity * 5);
    paint.color = Colors.white.withOpacity(intensity * 0.05);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    paint.maskFilter = null;
    paint.color = Colors.white.withOpacity(intensity * 0.3);
    for (int i = 0; i < (intensity * 15).round(); i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );
      final radius = random.nextDouble() * 8 + 2;

      final gradient = RadialGradient(
        colors: [Colors.white.withOpacity(intensity * 0.4), Colors.transparent],
      );

      final gradientPaint =
          Paint()
            ..shader = gradient.createShader(
              Rect.fromCircle(center: center, radius: radius),
            );

      canvas.drawCircle(center, radius, gradientPaint);
    }
  }

  void _paintShadowEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();

    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.max(size.width, size.height) * 0.8;

    final gradient = RadialGradient(
      center: Alignment.center,
      radius: 1.0,
      colors: [Colors.transparent, Colors.black.withOpacity(intensity * 0.8)],
      stops: [0.3, 1.0],
    );

    paint.shader = gradient.createShader(
      Rect.fromCircle(center: center, radius: maxRadius),
    );

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    final cornerPaint =
        Paint()
          ..color = Colors.black.withOpacity(intensity * 0.6)
          ..maskFilter = ui.MaskFilter.blur(
            ui.BlurStyle.normal,
            intensity * 20,
          );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width * 0.3, size.height * 0.3),
      cornerPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.7,
        size.height * 0.7,
        size.width * 0.3,
        size.height * 0.3,
      ),
      cornerPaint,
    );

    paint.color = Colors.black.withOpacity(intensity * 0.2);
    paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, intensity * 8);

    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.4, size.width, size.height * 0.2),
      paint,
    );

    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.4, 0, size.width * 0.2, size.height),
      paint,
    );
  }

  void _paintVHSEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();

    paint.color = Colors.black.withOpacity(intensity * 0.3);
    for (double y = 0; y < size.height; y += 2) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    final redPaint =
        Paint()
          ..colorFilter = ColorFilter.matrix([
            1,
            0,
            0,
            0,
            intensity * 20,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0.2,
            0,
          ])
          ..blendMode = BlendMode.screen;

    final bluePaint =
        Paint()
          ..colorFilter = ColorFilter.matrix([
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            0,
            1,
            0,
            intensity * 20,
            0,
            0,
            0,
            0.2,
            0,
          ])
          ..blendMode = BlendMode.screen;

    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), redPaint);
    canvas.translate(-intensity * 2, 0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
    canvas.restore();

    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), bluePaint);
    canvas.translate(intensity * 2, 0);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), Paint());
    canvas.restore();

    final random = math.Random(456);
    paint.color = Colors.white.withOpacity(intensity * 0.4);
    paint.strokeWidth = 1.0;

    for (int i = 0; i < (intensity * 8).round(); i++) {
      final y = random.nextDouble() * size.height;
      final jitter = (random.nextDouble() - 0.5) * intensity * 20;

      canvas.drawLine(Offset(jitter, y), Offset(size.width + jitter, y), paint);
    }

    paint.color = Colors.grey.withOpacity(intensity * 0.2);
    for (int i = 0; i < (intensity * 200).round(); i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 0.5, paint);
    }

    paint.color = const Color(0xFFE6B800).withOpacity(intensity * 0.1);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _paintSparkleEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();
    final random = math.Random(789);

    for (int i = 0; i < (intensity * 30).round(); i++) {
      final center = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height,
      );

      final sparkleSize = random.nextDouble() * intensity * 8 + 2;
      final brightness = random.nextDouble();

      paint.color = Colors.white.withOpacity(intensity * brightness);
      paint.maskFilter = ui.MaskFilter.blur(
        ui.BlurStyle.normal,
        sparkleSize * 0.5,
      );

      canvas.save();
      canvas.translate(center.dx, center.dy);

      for (int ray = 0; ray < 6; ray++) {
        canvas.rotate(math.pi / 3);
        canvas.drawLine(
          Offset(0, 0),
          Offset(0, -sparkleSize),
          paint..strokeWidth = 2.0,
        );
      }

      canvas.restore();

      final gradient = RadialGradient(
        colors: [
          Colors.white.withOpacity(intensity),
          Colors.yellow.withOpacity(intensity * 0.5),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      );

      paint.shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: sparkleSize),
      );
      paint.maskFilter = null;

      canvas.drawCircle(center, sparkleSize * 0.3, paint);
    }

    paint.shader = null;
    for (int i = 0; i < (intensity * 50).round(); i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final particleSize = random.nextDouble() * 3 + 1;

      paint.color = [
        Colors.yellow,
        Colors.grey,
        Colors.pink,
        Colors.cyan,
      ][random.nextInt(4)].withOpacity(intensity * 0.6);

      canvas.drawCircle(Offset(x, y), particleSize, paint);
    }

    final shimmerGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.pink.withOpacity(intensity * 0.1),
        Colors.purple.withOpacity(intensity * 0.1),
        Colors.blue.withOpacity(intensity * 0.1),
        Colors.cyan.withOpacity(intensity * 0.1),
        Colors.transparent,
      ],
    );

    paint.shader = shimmerGradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
  }

  void _paintMirrorEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(intensity * 0.4),
        Colors.transparent,
        Colors.white.withOpacity(intensity * 0.2),
        Colors.transparent,
        Colors.white.withOpacity(intensity * 0.3),
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    paint.shader = gradient.createShader(
      Rect.fromLTWH(0, 0, size.width, size.height),
    );

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

    paint.shader = null;
    paint.color = Colors.white.withOpacity(intensity * 0.5);
    paint.strokeWidth = 2.0;
    paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, intensity * 3);

    for (int i = 0; i < 5; i++) {
      final startX = size.width * (0.2 + i * 0.15);
      canvas.drawLine(
        Offset(startX, 0),
        Offset(startX + size.width * 0.3, size.height),
        paint,
      );
    }

    final center = Offset(size.width * 0.3, size.height * 0.3);
    final flareGradient = RadialGradient(
      colors: [
        Colors.white.withOpacity(intensity * 0.8),
        Colors.yellow.withOpacity(intensity * 0.4),
        Colors.transparent,
      ],
      stops: const [0.0, 0.3, 1.0],
    );

    paint.shader = flareGradient.createShader(
      Rect.fromCircle(center: center, radius: 100 * intensity),
    );
    paint.maskFilter = null;

    canvas.drawCircle(center, 50 * intensity, paint);

    paint.shader = null;
    paint.color = Colors.white.withOpacity(intensity * 0.2);
    paint.maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, 5);

    final bandHeight = size.height * 0.1;
    for (int i = 0; i < 3; i++) {
      final y = size.height * (0.2 + i * 0.3);
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, bandHeight), paint);
    }
  }

  void _paintDripEffect(Canvas canvas, Size size, double intensity) {
    final paint = Paint();
    final random = math.Random(321);

    for (int i = 0; i < (intensity * 15).round(); i++) {
      final startX = random.nextDouble() * size.width;
      final dripWidth = random.nextDouble() * intensity * 20 + 5;
      final dripLength = random.nextDouble() * size.height * intensity + 50;

      final colors = [
        Colors.red,
        Colors.blue,
        Colors.green,
        Colors.yellow,
        Colors.purple,
        Colors.orange,
      ];
      final dripColor = colors[random.nextInt(colors.length)];

      final path = Path();
      path.moveTo(startX, 0);

      final controlPoints = <Offset>[];
      for (double y = 0; y <= dripLength; y += 20) {
        final xVariation = (random.nextDouble() - 0.5) * dripWidth * 0.3;
        final width = dripWidth * (1 - (y / dripLength) * 0.7);

        controlPoints.add(Offset(startX + xVariation - width / 2, y));
        controlPoints.add(Offset(startX + xVariation + width / 2, y));
      }

      for (int j = 0; j < controlPoints.length - 2; j += 2) {
        if (j == 0) {
          path.moveTo(controlPoints[j].dx, controlPoints[j].dy);
        }
        path.lineTo(controlPoints[j].dx, controlPoints[j].dy);
      }

      for (int j = controlPoints.length - 1; j >= 1; j -= 2) {
        path.lineTo(controlPoints[j].dx, controlPoints[j].dy);
      }

      path.close();

      final gradient = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          dripColor.withOpacity(intensity * 0.8),
          dripColor.withOpacity(intensity * 0.4),
          dripColor.withOpacity(intensity * 0.1),
        ],
      );

      paint.shader = gradient.createShader(path.getBounds());
      canvas.drawPath(path, paint);

      paint.shader = null;
      paint.color = Colors.white.withOpacity(intensity * 0.3);
      paint.strokeWidth = 2.0;
      paint.style = PaintingStyle.stroke;

      final shinePath = Path();
      shinePath.moveTo(startX - dripWidth * 0.3, 0);
      shinePath.lineTo(startX - dripWidth * 0.2, dripLength * 0.7);

      canvas.drawPath(shinePath, paint);
      paint.style = PaintingStyle.fill;
    }

    paint.shader = null;
    for (int i = 0; i < (intensity * 20).round(); i++) {
      final x = random.nextDouble() * size.width;
      final y = size.height - random.nextDouble() * 50;
      final radius = random.nextDouble() * intensity * 8 + 2;

      paint.color = Colors.black.withOpacity(intensity * 0.6);
      canvas.drawCircle(Offset(x, y), radius, paint);

      for (int j = 0; j < 5; j++) {
        final dropX = x + (random.nextDouble() - 0.5) * radius * 4;
        final dropY = y + (random.nextDouble() - 0.5) * radius * 2;
        final dropSize = random.nextDouble() * radius * 0.3;

        canvas.drawCircle(Offset(dropX, dropY), dropSize, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class AdvancedFramePainter extends CustomPainter {
  final String frameType;
  final Color frameColor;
  final double frameThickness;
  final double frameOpacity;
  final Size canvasSize;

  AdvancedFramePainter({
    required this.frameType,
    required this.frameColor,
    required this.frameThickness,
    required this.frameOpacity,
    required this.canvasSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = frameColor.withOpacity(frameOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = frameThickness;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    switch (frameType) {
      case 'Classic':
        _drawClassicFrame(canvas, size, paint);
        break;
      case 'Vintage':
        _drawVintageFrame(canvas, size, paint);
        break;
      case 'Modern':
        _drawModernFrame(canvas, size, paint);
        break;
      case 'Polaroid':
        _drawPolaroidFrame(canvas, size, paint);
        break;
      case 'Film Strip':
        _drawFilmStripFrame(canvas, size, paint);
        break;
      case 'Sketch':
        _drawSketchFrame(canvas, size, paint);
        break;
      case 'Gold Luxury':
        _drawGoldLuxuryFrame(canvas, size, paint);
        break;
      case 'Neon Glow':
        _drawNeonGlowFrame(canvas, size, paint);
        break;
      case 'Wood Texture':
        _drawWoodTextureFrame(canvas, size, paint);
        break;
      case 'Metal Chrome':
        _drawMetalChromeFrame(canvas, size, paint);
        break;
      case 'Art Deco':
        _drawArtDecoFrame(canvas, size, paint);
        break;
      case 'Minimalist':
        _drawMinimalistFrame(canvas, size, paint);
        break;
      default:
        canvas.drawRect(rect, paint);
    }
  }

  void _drawClassicFrame(Canvas canvas, Size size, Paint paint) {
    final rect = Rect.fromLTWH(
      frameThickness / 2,
      frameThickness / 2,
      size.width - frameThickness,
      size.height - frameThickness,
    );
    canvas.drawRect(rect, paint);

    paint.strokeWidth = frameThickness * 0.3;
    final innerRect = Rect.fromLTWH(
      frameThickness * 1.5,
      frameThickness * 1.5,
      size.width - frameThickness * 3,
      size.height - frameThickness * 3,
    );
    canvas.drawRect(innerRect, paint);
  }

  void _drawVintageFrame(Canvas canvas, Size size, Paint paint) {
    paint.color = const Color(
      0xFFD4AF37,
    ).withOpacity(frameOpacity); // Gold color

    final outerRect = Rect.fromLTWH(0, 0, size.width, size.height);
    paint.strokeWidth = frameThickness;
    canvas.drawRect(outerRect, paint);

    _drawVintageCorners(canvas, size, paint);
  }

  void _drawModernFrame(Canvas canvas, Size size, Paint paint) {
    paint.strokeWidth = frameThickness * 0.5;
    paint.color = frameColor.withOpacity(frameOpacity * 0.8);

    for (int i = 0; i < 3; i++) {
      final offset = i * (frameThickness * 0.3);
      final rect = Rect.fromLTWH(
        offset,
        offset,
        size.width - offset * 2,
        size.height - offset * 2,
      );
      canvas.drawRect(rect, paint);
    }
  }

  void _drawPolaroidFrame(Canvas canvas, Size size, Paint paint) {
    paint.color = Colors.white.withOpacity(frameOpacity);
    paint.style = PaintingStyle.fill;

    final topMargin = frameThickness;
    final sideMargin = frameThickness;
    final bottomMargin = frameThickness * 3; // Polaroid style

    final outerRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final innerRect = Rect.fromLTWH(
      sideMargin,
      topMargin,
      size.width - sideMargin * 2,
      size.height - topMargin - bottomMargin,
    );

    canvas.saveLayer(outerRect, Paint());
    canvas.drawRect(outerRect, paint);

    paint.blendMode = BlendMode.clear;
    canvas.drawRect(innerRect, paint);

    canvas.restore();
  }

  void _drawFilmStripFrame(Canvas canvas, Size size, Paint paint) {
    paint.color = Colors.black.withOpacity(frameOpacity);
    paint.style = PaintingStyle.fill;

    final perfSize = frameThickness * 0.3;
    final spacing = frameThickness * 0.8;

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, frameThickness), paint);
    canvas.drawRect(
      Rect.fromLTWH(
        0,
        size.height - frameThickness,
        size.width,
        frameThickness,
      ),
      paint,
    );

    paint.color = Colors.white;
    for (double x = spacing; x < size.width; x += spacing) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x - perfSize / 2,
            frameThickness * 0.2,
            perfSize,
            perfSize * 1.5,
          ),
          Radius.circular(perfSize * 0.3),
        ),
        paint,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x - perfSize / 2,
            size.height - frameThickness * 0.8,
            perfSize,
            perfSize * 1.5,
          ),
          Radius.circular(perfSize * 0.3),
        ),
        paint,
      );
    }
  }

  void _drawSketchFrame(Canvas canvas, Size size, Paint paint) {
    paint.strokeWidth = frameThickness * 0.8;
    paint.color = frameColor.withOpacity(frameOpacity);
    paint.style = PaintingStyle.stroke;

    final path = Path();
    final rect = Rect.fromLTWH(
      frameThickness / 2,
      frameThickness / 2,
      size.width - frameThickness,
      size.height - frameThickness,
    );

    path.moveTo(rect.left + 2, rect.top);
    path.lineTo(rect.right - 3, rect.top + 1);
    path.lineTo(rect.right + 1, rect.bottom - 2);
    path.lineTo(rect.left + 1, rect.bottom + 1);
    path.close();

    canvas.drawPath(path, paint);

    _drawSketchHatching(canvas, size, paint);
  }

  void _drawGoldLuxuryFrame(Canvas canvas, Size size, Paint paint) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final gradient = const LinearGradient(
      colors: [Color(0xFFFFD700), Color(0xFFB8860B), Color(0xFFFFD700)],
      stops: [0.0, 0.5, 1.0],
    );

    paint.shader = gradient.createShader(rect);
    paint.strokeWidth = frameThickness;
    paint.style = PaintingStyle.stroke;

    canvas.drawRect(rect, paint);

    _drawLuxuryDecorations(canvas, size, paint);
  }

  void _drawNeonGlowFrame(Canvas canvas, Size size, Paint paint) {
    final rect = Rect.fromLTWH(
      frameThickness,
      frameThickness,
      size.width - frameThickness * 2,
      size.height - frameThickness * 2,
    );

    for (int i = 5; i > 0; i--) {
      paint.strokeWidth = frameThickness + i * 2;
      paint.color = frameColor.withOpacity(frameOpacity * 0.1 * i);
      canvas.drawRect(rect, paint);
    }

    paint.strokeWidth = frameThickness * 0.3;
    paint.color = frameColor.withOpacity(frameOpacity);
    canvas.drawRect(rect, paint);
  }

  void _drawWoodTextureFrame(Canvas canvas, Size size, Paint paint) {
    paint.color = const Color(0xFF8B4513).withOpacity(frameOpacity);
    paint.strokeWidth = frameThickness;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(rect, paint);

    paint.strokeWidth = 1;
    paint.color = const Color(0xFF654321).withOpacity(frameOpacity * 0.7);
    for (int i = 0; i < frameThickness.toInt(); i += 3) {
      canvas.drawLine(
        Offset(0, i.toDouble()),
        Offset(size.width, i.toDouble()),
        paint,
      );
      canvas.drawLine(
        Offset(0, size.height - i),
        Offset(size.width, size.height - i),
        paint,
      );
    }
  }

  void _drawMetalChromeFrame(Canvas canvas, Size size, Paint paint) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    final gradient = const LinearGradient(
      colors: [Color(0xFFE8E8E8), Color(0xFFB8B8B8), Color(0xFFE8E8E8)],
      stops: [0.0, 0.5, 1.0],
    );

    paint.shader = gradient.createShader(rect);
    paint.strokeWidth = frameThickness;
    canvas.drawRect(rect, paint);

    paint.shader = null;
    paint.color = Colors.white.withOpacity(frameOpacity * 0.8);
    paint.strokeWidth = 2;
    canvas.drawLine(
      Offset(frameThickness, frameThickness),
      Offset(size.width - frameThickness, frameThickness),
      paint,
    );
  }

  void _drawArtDecoFrame(Canvas canvas, Size size, Paint paint) {
    paint.color = frameColor.withOpacity(frameOpacity);
    paint.strokeWidth = frameThickness;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(rect, paint);

    _drawArtDecoPattern(canvas, size, paint);
  }

  void _drawMinimalistFrame(Canvas canvas, Size size, Paint paint) {
    paint.strokeWidth = frameThickness * 0.5;
    paint.color = frameColor.withOpacity(frameOpacity * 0.6);

    final rect = Rect.fromLTWH(
      frameThickness / 4,
      frameThickness / 4,
      size.width - frameThickness / 2,
      size.height - frameThickness / 2,
    );
    canvas.drawRect(rect, paint);
  }

  void _drawVintageCorners(Canvas canvas, Size size, Paint paint) {
    final cornerSize = frameThickness * 0.8;
    paint.strokeWidth = 2;

    final path = Path();
    path.moveTo(cornerSize, frameThickness);
    path.lineTo(frameThickness, frameThickness);
    path.lineTo(frameThickness, cornerSize);
    canvas.drawPath(path, paint);
  }

  void _drawSketchHatching(Canvas canvas, Size size, Paint paint) {
    paint.strokeWidth = 1;
    final hatchSpacing = frameThickness * 0.2;

    for (int i = 0; i < 5; i++) {
      final offset = i * hatchSpacing;

      canvas.drawLine(Offset(offset, 0), Offset(0, offset), paint);

      canvas.drawLine(
        Offset(size.width - offset, 0),
        Offset(size.width, offset),
        paint,
      );
    }
  }

  void _drawLuxuryDecorations(Canvas canvas, Size size, Paint paint) {
    paint.strokeWidth = 2;
    final decorSize = frameThickness * 0.6;

    final ornamentPath = Path();
    ornamentPath.moveTo(decorSize, decorSize);
    ornamentPath.quadraticBezierTo(
      decorSize * 1.5,
      decorSize * 0.5,
      decorSize * 2,
      decorSize,
    );
    canvas.drawPath(ornamentPath, paint);
  }

  void _drawArtDecoPattern(Canvas canvas, Size size, Paint paint) {
    paint.strokeWidth = 1;
    final patternSize = frameThickness * 0.3;

    for (int i = 0; i < 3; i++) {
      final offset = i * patternSize;
      canvas.drawLine(
        Offset(offset, frameThickness),
        Offset(frameThickness, offset),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class BrushPreviewPainter extends CustomPainter {
  final String brushType;
  final Color color;
  final double strokeWidth;
  final double opacity;

  BrushPreviewPainter({
    required this.brushType,
    required this.color,
    required this.strokeWidth,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color.withValues(alpha: opacity)
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    switch (brushType) {
      case 'marker':
        paint.style = PaintingStyle.stroke;
        break;
      case 'highlighter':
        paint.style = PaintingStyle.stroke;
        paint.strokeCap = StrokeCap.square;
        break;
      case 'pencil':
        paint.style = PaintingStyle.stroke;
        paint.strokeCap = StrokeCap.round;
        break;
      default: // pen
        paint.style = PaintingStyle.stroke;
        break;
    }

    final path = Path();
    path.moveTo(size.width * 0.2, size.height * 0.5);
    path.quadraticBezierTo(
      size.width * 0.5,
      size.height * 0.3,
      size.width * 0.8,
      size.height * 0.5,
    );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class EnhancedDoodlePainter extends CustomPainter {
  final List<DoodlePath> paths;
  final DoodlePath? currentPath;
  final bool isDrawing;

  EnhancedDoodlePainter({
    required this.paths,
    this.currentPath,
    this.isDrawing = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final doodlePath in paths) {
      _drawPath(canvas, doodlePath);
    }

    if (currentPath != null && isDrawing) {
      _drawPath(canvas, currentPath!);
    }
  }

  void _drawPath(Canvas canvas, DoodlePath doodlePath) {
    if (doodlePath.points.isEmpty) return;

    final paint =
        Paint()
          ..color = doodlePath.color.withValues(
            alpha: doodlePath.opacity ?? 1.0,
          )
          ..strokeWidth = doodlePath.strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke;

    switch (doodlePath.brushType) {
      case 'marker':
        paint.strokeCap = StrokeCap.square;
        break;
      case 'highlighter':
        paint.strokeCap = StrokeCap.square;
        paint.color = paint.color.withValues(alpha: 0.4);
        break;
      case 'pencil':
        break;
    }

    if (doodlePath.points.length == 1) {
      canvas.drawCircle(
        doodlePath.points.first,
        doodlePath.strokeWidth / 2,
        paint,
      );
    } else {
      final path = Path();
      path.moveTo(doodlePath.points.first.dx, doodlePath.points.first.dy);

      for (int i = 1; i < doodlePath.points.length; i++) {
        path.lineTo(doodlePath.points[i].dx, doodlePath.points[i].dy);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class VHSWarpPainter extends CustomPainter {
  final double intensity;
  final double time;

  VHSWarpPainter(this.intensity, this.time);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(intensity * 0.1)
          ..strokeWidth = 2.0;

    for (int i = 0; i < 5; i++) {
      final path = Path();
      final startY = size.height * (0.2 + i * 0.15);

      path.moveTo(0, startY);

      for (double x = 0; x <= size.width; x += 10) {
        final warp =
            math.sin((x / size.width) * math.pi * 2 + time + i) * intensity * 8;
        path.lineTo(x, startY + warp);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class NyotaStyleGridPainter extends CustomPainter {
  final Color primaryColor;
  final double scale;
  final double rotation;

  NyotaStyleGridPainter({
    required this.primaryColor,
    required this.scale,
    required this.rotation,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = primaryColor.withOpacity(0.3)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;

    final width = size.width;
    final height = size.height;

    for (int i = 1; i <= 2; i++) {
      final x = width * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, height), paint);
    }

    for (int i = 1; i <= 2; i++) {
      final y = height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(width, y), paint);
    }

    if (scale > 1.5) {
      final centerPaint =
          Paint()
            ..color = primaryColor.withOpacity(0.5)
            ..strokeWidth = 1.5
            ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(width / 2, height * 0.3),
        Offset(width / 2, height * 0.7),
        centerPaint,
      );

      canvas.drawLine(
        Offset(width * 0.3, height / 2),
        Offset(width * 0.7, height / 2),
        centerPaint,
      );
    }

    if (rotation.abs() > 1.0) {
      final arcPaint =
          Paint()
            ..color = Colors.orange.withOpacity(0.6)
            ..strokeWidth = 2.0
            ..style = PaintingStyle.stroke;

      final center = Offset(width / 2, height / 2);
      final radius = math.min(width, height) * 0.15;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        0,
        rotation * math.pi / 180,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(NyotaStyleGridPainter oldDelegate) {
    return oldDelegate.scale != scale ||
        oldDelegate.rotation != rotation ||
        oldDelegate.primaryColor != primaryColor;
  }
}

class LightningPainter extends CustomPainter {
  final double startX;
  final int segments;
  final double intensity;
  final math.Random random;

  LightningPainter({
    required this.startX,
    required this.segments,
    required this.intensity,
    required this.random,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(intensity * 0.9)
          ..strokeWidth = 2 + intensity * 3
          ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(startX, 0);

    double currentX = startX;
    double currentY = 0;

    for (int i = 0; i < segments; i++) {
      currentY += size.height / segments;
      currentX += (random.nextDouble() - 0.5) * 40 * intensity;
      currentX = currentX.clamp(0, size.width);
      path.lineTo(currentX, currentY);
    }

    canvas.drawPath(path, paint);

    paint.strokeWidth = 8 + intensity * 6;
    paint.color = Colors.blue.withOpacity(intensity * 0.3);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class CroppedImagePainter extends CustomPainter {
  final Uint8List imageBytes;
  final Rect sourceRect;

  CroppedImagePainter({required this.imageBytes, required this.sourceRect});

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CroppedImagePainterFixed extends CustomPainter {
  final ui.Image image;
  final Rect sourceRect;

  CroppedImagePainterFixed({required this.image, required this.sourceRect});

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..filterQuality = FilterQuality.high
          ..isAntiAlias = true;

    final imageWidth = image.width.toDouble();
    final imageHeight = image.height.toDouble();

    final srcRect = Rect.fromLTWH(
      sourceRect.left * imageWidth,
      sourceRect.top * imageHeight,
      sourceRect.width * imageWidth,
      sourceRect.height * imageHeight,
    );

    final dstRect = Rect.fromLTWH(0, 0, size.width, size.height);

    canvas.drawImageRect(image, srcRect, dstRect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! CroppedImagePainterFixed ||
        oldDelegate.sourceRect != sourceRect;
  }
}

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
class PatternPainter extends CustomPainter {
  final String patternType;
  final double scale;

  PatternPainter(this.patternType, {this.scale = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1 + (scale * 0.1).clamp(0.0, 0.3))
      ..strokeWidth = (scale * 1.5).clamp(0.5, 3.0);

    switch (patternType) {
      case 'dots':
        _drawDots(canvas, size, paint);
        break;
      case 'lines':
        _drawLines(canvas, size, paint);
        break;
      case 'grid':
        _drawGrid(canvas, size, paint);
        break;
      case 'diagonal':
        _drawDiagonal(canvas, size, paint);
        break;
    }
  }

  void _drawDots(Canvas canvas, Size size, Paint paint) {
    // Inverse scaling for density (lower scale = more dense)
    final spacing = (40.0 / scale).clamp(8.0, 80.0);
    final dotSize = (scale * 2.0).clamp(1.0, 6.0);
    
    for (double x = spacing / 2; x < size.width; x += spacing) {
      for (double y = spacing / 2; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), dotSize, paint);
      }
    }
  }

  void _drawLines(Canvas canvas, Size size, Paint paint) {
    final spacing = (30.0 / scale).clamp(5.0, 60.0);
    
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawGrid(Canvas canvas, Size size, Paint paint) {
    final spacing = (50.0 / scale).clamp(10.0, 100.0);
    
    // Vertical lines
    for (double x = spacing; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Horizontal lines
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawDiagonal(Canvas canvas, Size size, Paint paint) {
    final spacing = (35.0 / scale).clamp(8.0, 70.0);
    
    // Diagonal lines from top-left to bottom-right
    for (double i = -size.height; i < size.width + size.height; i += spacing) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

// FIXED: Wave Text Painter for Proper Tilde/Wave Effect
class WaveTextPainter extends CustomPainter {
  final String text;
  final double intensity;
  
  WaveTextPainter(this.text, this.intensity);
  
  @override
  void paint(Canvas canvas, Size size) {
    final textStyle = TextStyle(
      fontSize: 24,
      color: Colors.white,
      fontWeight: FontWeight.normal,
    );
    
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    
    // Paint each character with wave offset
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      final charPainter = TextPainter(
        text: TextSpan(text: char, style: textStyle),
        textDirection: TextDirection.ltr,
      );
      charPainter.layout();
      
      final charWidth = charPainter.width;
      final xOffset = i * charWidth * 0.8;
      final waveOffset = math.sin((i / text.length) * 4 * math.pi) * intensity * 20;
      
      charPainter.paint(canvas, Offset(xOffset, waveOffset));
    }
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// FIXED: Heart Clipper for Heart Shape
class HeartClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    final width = size.width;
    final height = size.height;
    
    // Heart shape path
    path.moveTo(width * 0.5, height * 0.25);
    path.cubicTo(width * 0.2, height * 0.1, width * 0.1, height * 0.6, width * 0.5, height);
    path.cubicTo(width * 0.9, height * 0.6, width * 0.8, height * 0.1, width * 0.5, height * 0.25);
    
    return path;
  }
  
  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
// ==================== CUSTOM PAINTERS FOR PERFECT BENDING ====================

// POINT 15: Perfect Arc Text Painter (Like Your Images)
class PerfectArcTextPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final double radius;
  final Color shadowColor;
  final Offset shadowOffset;
  final double shadowBlur;
  final Color borderColor;
  final double borderWidth;
  final Color glowColor;
  final double glowIntensity;

  PerfectArcTextPainter({
    required this.text,
    required this.style,
    required this.radius,
    required this.shadowColor,
    required this.shadowOffset,
    required this.shadowBlur,
    required this.borderColor,
    required this.borderWidth,
    required this.glowColor,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final totalAngle = math.pi; // Half circle
    final angleStep = totalAngle / (text.length - 1);
    
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      final angle = -math.pi / 2 + (i * angleStep);
      
      final x = center.dx + math.cos(angle) * radius;
      final y = center.dy + math.sin(angle) * radius;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(angle + math.pi / 2);
      
      // Draw with all effects
      drawCharWithEffects(canvas, char, Offset.zero);
      
      canvas.restore();
    }
  }
  
  void drawCharWithEffects(Canvas canvas, String char, Offset offset) {
    final textPainter = TextPainter(
      text: TextSpan(text: char, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    
    // Shadow
    if (shadowBlur > 0) {
      final shadowPainter = TextPainter(
        text: TextSpan(text: char, style: style.copyWith(color: shadowColor)),
        textDirection: TextDirection.ltr,
      );
      shadowPainter.layout();
      shadowPainter.paint(canvas, offset + shadowOffset);
    }
    
    // Border
    if (borderWidth > 0) {
      final borderPainter = TextPainter(
        text: TextSpan(text: char, style: style.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = borderWidth
            ..color = borderColor,
        )),
        textDirection: TextDirection.ltr,
      );
      borderPainter.layout();
      borderPainter.paint(canvas, offset);
    }
    
    // Main text
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// POINT 15: Perfect Tilde Text Painter
class PerfectTildeTextPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final double amplitude;
  final Color shadowColor;
  final Offset shadowOffset;
  final double shadowBlur;
  final Color borderColor;
  final double borderWidth;
  final Color glowColor;
  final double glowIntensity;

  PerfectTildeTextPainter({
    required this.text,
    required this.style,
    required this.amplitude,
    required this.shadowColor,
    required this.shadowOffset,
    required this.shadowBlur,
    required this.borderColor,
    required this.borderWidth,
    required this.glowColor,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final charWidth = size.width / text.length;
    
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      final progress = i / (text.length - 1);
      final waveY = math.sin(progress * 3 * math.pi) * amplitude;
      
      final x = i * charWidth;
      final y = size.height / 2 + waveY;
      
      canvas.save();
      canvas.translate(x, y);
      
      drawCharWithEffects(canvas, char, Offset.zero);
      
      canvas.restore();
    }
  }
  
  void drawCharWithEffects(Canvas canvas, String char, Offset offset) {
    final textPainter = TextPainter(
      text: TextSpan(text: char, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    
    // All effects preserved in bend
    if (shadowBlur > 0) {
      final shadowPainter = TextPainter(
        text: TextSpan(text: char, style: style.copyWith(color: shadowColor)),
        textDirection: TextDirection.ltr,
      );
      shadowPainter.layout();
      shadowPainter.paint(canvas, offset + shadowOffset);
    }
    
    if (borderWidth > 0) {
      final borderPainter = TextPainter(
        text: TextSpan(text: char, style: style.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = borderWidth
            ..color = borderColor,
        )),
        textDirection: TextDirection.ltr,
      );
      borderPainter.layout();
      borderPainter.paint(canvas, offset);
    }
    
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// POINT 15: Perfect Heart Text Painter
class PerfectHeartTextPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final double heartSize;
  final Color shadowColor;
  final Offset shadowOffset;
  final double shadowBlur;
  final Color borderColor;
  final double borderWidth;
  final Color glowColor;
  final double glowIntensity;

  PerfectHeartTextPainter({
    required this.text,
    required this.style,
    required this.heartSize,
    required this.shadowColor,
    required this.shadowOffset,
    required this.shadowBlur,
    required this.borderColor,
    required this.borderWidth,
    required this.glowColor,
    required this.glowIntensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = heartSize / 100;
    
    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      final t = (i / text.length) * 2 * math.pi;
      
      // Heart parametric equations
      final x = center.dx + (16 * math.pow(math.sin(t), 3) * scale);
      final y = center.dy - ((13 * math.cos(t) - 5 * math.cos(2 * t) - 
                 2 * math.cos(3 * t) - math.cos(4 * t)) * scale);
      
      canvas.save();
      canvas.translate(x, y);
      
      drawCharWithEffects(canvas, char, Offset.zero);
      
      canvas.restore();
    }
  }
  
  void drawCharWithEffects(Canvas canvas, String char, Offset offset) {
    final textPainter = TextPainter(
      text: TextSpan(text: char, style: style),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    
    // All effects work in heart bend
    if (shadowBlur > 0) {
      final shadowPainter = TextPainter(
        text: TextSpan(text: char, style: style.copyWith(color: shadowColor)),
        textDirection: TextDirection.ltr,
      );
      shadowPainter.layout();
      shadowPainter.paint(canvas, offset + shadowOffset);
    }
    
    if (borderWidth > 0) {
      final borderPainter = TextPainter(
        text: TextSpan(text: char, style: style.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = borderWidth
            ..color = borderColor,
        )),
        textDirection: TextDirection.ltr,
      );
      borderPainter.layout();
      borderPainter.paint(canvas, offset);
    }
    
    textPainter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
// ==================== PART 3: CIRCULAR TEXT BEND PAINTER ====================

class CircularTextBendPainter extends CustomPainter {
  final String text;
  final TextStyle style;
  final String bendMode;
  final double intensity;
  final double borderWidth;
  final Color borderColor;
  final Offset shadowOffset;
  final double shadowBlur;
  final Color shadowColor;
  final double glowIntensity;
  final Color glowColor;
  final int glowStyle;
  final bool hasBackground;
  final Color backgroundColor;

  CircularTextBendPainter({
    required this.text,
    required this.style,
    required this.bendMode,
    required this.intensity,
    this.borderWidth = 0,
    this.borderColor = Colors.black,
    this.shadowOffset = Offset.zero,
    this.shadowBlur = 0,
    this.shadowColor = Colors.black,
    this.glowIntensity = 0,
    this.glowColor = Colors.white,
    this.glowStyle = 1,
    this.hasBackground = false,
    this.backgroundColor = Colors.white,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (text.isEmpty) return;
    
    switch (bendMode) {
      case 'Arc':
        _paintArcText(canvas, size);
        break;
      case 'Tilde':
        _paintTildeText(canvas, size);
        break;
      case 'Heart':
        _paintHeartText(canvas, size);
        break;
      default:
        _paintStraightText(canvas, size);
    }
  }
  
  void _paintArcText(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = 80 + (intensity * 50); // Adjustable radius based on intensity
    
    // Calculate text metrics
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final characters = text.split('');
    final charWidths = <double>[];
    
    // Measure each character
    for (final char in characters) {
      textPainter.text = TextSpan(text: char, style: style);
      textPainter.layout();
      charWidths.add(textPainter.width);
    }
    
    // Calculate total arc length and start angle
    final totalWidth = charWidths.fold(0.0, (sum, width) => sum + width);
    final arcAngle = (totalWidth / radius).clamp(0.0, math.pi * 1.5); // Max 270 degrees
    final startAngle = -arcAngle / 2; // Center the text on the arc
    
    double currentAngle = startAngle;
    
    for (int i = 0; i < characters.length; i++) {
      final char = characters[i];
      final charWidth = charWidths[i];
      
      // Calculate position on arc
      final x = centerX + radius * math.cos(currentAngle);
      final y = centerY + radius * math.sin(currentAngle);
      
      // Calculate rotation angle for character
      final rotationAngle = currentAngle + math.pi / 2;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotationAngle);
      
      // Render character with all effects
      _renderCharacterWithEffects(canvas, char, Offset(-charWidth / 2, -style.fontSize! / 2));
      
      canvas.restore();
      
      // Move to next character position
      final charAngle = charWidth / radius;
      currentAngle += charAngle;
    }
  }
  
  void _paintTildeText(Canvas canvas, Size size) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final characters = text.split('');
    final charWidths = <double>[];
    
    // Measure characters
    for (final char in characters) {
      textPainter.text = TextSpan(text: char, style: style);
      textPainter.layout();
      charWidths.add(textPainter.width);
    }
    
    final totalWidth = charWidths.fold(0.0, (sum, width) => sum + width);
    final startX = (size.width - totalWidth) / 2;
    final baseY = size.height / 2;
    
    double currentX = startX;
    
    for (int i = 0; i < characters.length; i++) {
      final char = characters[i];
      final charWidth = charWidths[i];
      
      // Calculate wave position
      final waveProgress = (currentX - startX) / totalWidth;
      final waveY = math.sin(waveProgress * math.pi * 3) * intensity * 20;
      final waveRotation = math.cos(waveProgress * math.pi * 3) * intensity * 0.3;
      
      final x = currentX + charWidth / 2;
      final y = baseY + waveY;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(waveRotation);
      
      _renderCharacterWithEffects(canvas, char, Offset(-charWidth / 2, -style.fontSize! / 2));
      
      canvas.restore();
      
      currentX += charWidth;
    }
  }
  
  void _paintHeartText(Canvas canvas, Size size) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final characters = text.split('');
    final charWidths = <double>[];
    
    for (final char in characters) {
      textPainter.text = TextSpan(text: char, style: style);
      textPainter.layout();
      charWidths.add(textPainter.width);
    }
    
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scale = intensity * 3 + 1; // Scale factor based on intensity
    
    for (int i = 0; i < characters.length; i++) {
      final char = characters[i];
      final charWidth = charWidths[i];
      
      // Heart curve parametric equations
      final t = (i / (characters.length - 1)) * 2 * math.pi;
      final heartX = 16 * math.pow(math.sin(t), 3);
      final heartY = 13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t);
      
      final x = centerX + heartX * scale;
      final y = centerY - heartY * scale; // Flip Y for proper orientation
      
      // Calculate rotation based on heart curve tangent
      final tangentAngle = _calculateHeartTangent(t);
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(tangentAngle);
      
      _renderCharacterWithEffects(canvas, char, Offset(-charWidth / 2, -style.fontSize! / 2));
      
      canvas.restore();
    }
  }
  
  double _calculateHeartTangent(double t) {
    // Calculate tangent angle for heart curve
    final dx = 48 * math.pow(math.sin(t), 2) * math.cos(t);
    final dy = -13 * math.sin(t) + 10 * math.sin(2 * t) + 6 * math.sin(3 * t) + 4 * math.sin(4 * t);
    return math.atan2(dy, dx);
  }
  
  void _paintStraightText(Canvas canvas, Size size) {
    final textPainter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );
    textPainter.layout(maxWidth: size.width);
    
    final x = (size.width - textPainter.width) / 2;
    final y = (size.height - textPainter.height) / 2;
    
    _renderTextWithEffects(canvas, textPainter, Offset(x, y));
  }
  
  void _renderCharacterWithEffects(Canvas canvas, String char, Offset position) {
    final charPainter = TextPainter(
      text: TextSpan(text: char, style: style),
      textDirection: TextDirection.ltr,
    );
    charPainter.layout();
    
    _renderTextWithEffects(canvas, charPainter, position);
  }
  
  void _renderTextWithEffects(Canvas canvas, TextPainter textPainter, Offset position) {
    // Background
    if (hasBackground) {
      final bgRect = Rect.fromLTWH(
        position.dx - 4,
        position.dy - 2,
        textPainter.width + 8,
        textPainter.height + 4,
      );
      final bgPaint = Paint()..color = backgroundColor.withOpacity(0.8);
      canvas.drawRRect(
        RRect.fromRectAndRadius(bgRect, const Radius.circular(4)),
        bgPaint,
      );
    }
    
    // Shadow
    if (shadowBlur > 0 || shadowOffset != Offset.zero) {
      final shadowPainter = TextPainter(
        text: TextSpan(
          text: textPainter.text!.toPlainText(),
          style: style.copyWith(color: shadowColor),
        ),
        textDirection: TextDirection.ltr,
      );
      shadowPainter.layout();
      
      if (shadowBlur > 0) {
        final shadowPaint = Paint()
          ..color = shadowColor
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, shadowBlur);
        canvas.drawRect(
          Rect.fromLTWH(
            position.dx + shadowOffset.dx,
            position.dy + shadowOffset.dy,
            shadowPainter.width,
            shadowPainter.height,
          ),
          shadowPaint,
        );
      }
      
      shadowPainter.paint(canvas, position + shadowOffset);
    }
    
    // Glow
    if (glowIntensity > 0) {
      for (int i = 1; i <= 3; i++) {
        final glowPainter = TextPainter(
          text: TextSpan(
            text: textPainter.text!.toPlainText(),
            style: style.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = i * 2.0 * glowIntensity
                ..color = glowColor.withOpacity(0.5 / i),
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        glowPainter.layout();
        glowPainter.paint(canvas, position);
      }
    }
    
    // Border
    if (borderWidth > 0) {
      final borderPainter = TextPainter(
        text: TextSpan(
          text: textPainter.text!.toPlainText(),
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = borderWidth
              ..color = borderColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      borderPainter.layout();
      borderPainter.paint(canvas, position);
    }
    
    // Main text
    textPainter.paint(canvas, position);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}