import 'package:flutter/material.dart';
import 'dart:math' as math;

/// A sophisticated Moroccan Zellij pattern for backgrounds.
/// Uses interlocking 8-pointed stars with varying stroke weights for a premium feel.
class IslamicGeometricBG extends CustomPainter {
  final Color color;
  IslamicGeometricBG({this.color = const Color(0xFFC5A059)}); // Use Antique Gold

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.025) // Very subtle
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const spacing = 120.0; // Increased spacing
    final radius = spacing * 0.4;
    
    for (double x = -spacing; x <= size.width + spacing; x += spacing) {
      for (double y = -spacing; y <= size.height + spacing; y += spacing) {
        _drawZellijElement(canvas, Offset(x, y), radius, paint);
        // Interlock
        _drawZellijElement(canvas, Offset(x + spacing/2, y + spacing/2), radius, paint);
      }
    }
  }

  void _drawZellijElement(Canvas canvas, Offset center, double radius, Paint paint) {
    // Only draw if visible (optimization for very large scroll views if needed, 
    // but here we just simplify the shape slightly)
    final path = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * math.pi / 180;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);

    // Subtle inner star
    final innerRadius = radius * 0.5;
    final innerPath = Path();
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45 + 22.5) * math.pi / 180;
      final x = center.dx + innerRadius * math.cos(angle);
      final y = center.dy + innerRadius * math.sin(angle);
      if (i == 0) {
        innerPath.moveTo(x, y);
      } else {
        innerPath.lineTo(x, y);
      }
    }
    innerPath.close();
    final innerPaint = Paint()
      ..color = color.withValues(alpha: 0.05) // Slightly more visible for modernity
      ..strokeWidth = 0.4
      ..style = PaintingStyle.stroke;
    
    // Modernized geometric element: interlaced squares (Rub el Hizb style)
    _drawRubElHizb(canvas, center, radius * 0.6, innerPaint);
  }

  void _drawRubElHizb(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    
    for (int i = 0; i < 2; i++) {
      canvas.rotate(math.pi / 4 * i);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: size, height: size),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(IslamicGeometricBG oldDelegate) => oldDelegate.color != color;
}

/// Ottoman & Moroccan Tezhip (Illumination) inspired border painter.
/// Combines gold leaf style scrollwork with modern clean lines.
class TezhipBorderPainter extends CustomPainter {
  final Color color;
  final bool isFull;
  TezhipBorderPainter({this.color = const Color(0xFFD4AF37), this.isFull = false});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));
    
    // Modern Glassmorphism/Tezhip Hybrid Border
    final borderPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color.withValues(alpha: 0.8),
          color.withValues(alpha: 0.2),
          color.withValues(alpha: 0.8),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    canvas.drawRRect(rrect, borderPaint);

    // Subtle inner line for manuscript feel
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.deflate(6), const Radius.circular(16)),
      Paint()
        ..color = color.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );

    // Tezhip-style Corner Accents (Improved Moroccan style)
    _drawTezhipCorner(canvas, size, 0, 0, 0); // Top Left
    _drawTezhipCorner(canvas, size, size.width, 0, math.pi / 2); // Top Right
    _drawTezhipCorner(canvas, size, size.width, size.height, math.pi); // Bottom Right
    _drawTezhipCorner(canvas, size, 0, size.height, -math.pi / 2); // Bottom Left
    
    if (isFull) {
      _drawSideDetail(canvas, size, size.width / 2, 0, 0); // Top
      _drawSideDetail(canvas, size, size.width / 2, size.height, math.pi); // Bottom
    }
  }

  void _drawTezhipCorner(Canvas canvas, Size size, double x, double y, double rotation) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);
    
    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final path = Path();
    // Elegant Arabesque curve
    path.moveTo(4, 30);
    path.quadraticBezierTo(4, 4, 30, 4);
    
    // Tiny gold leaf
    final leafPath = Path();
    leafPath.moveTo(4, 4);
    leafPath.quadraticBezierTo(12, 0, 16, 4);
    leafPath.quadraticBezierTo(12, 8, 4, 4);
    
    canvas.drawPath(path, paint);
    canvas.drawPath(leafPath, Paint()..color = color.withValues(alpha: 0.4)..style = PaintingStyle.fill);
    
    canvas.restore();
  }

  void _drawSideDetail(Canvas canvas, Size size, double x, double y, double rotation) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);
    
    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(4, 6);
    path.lineTo(0, 12);
    path.lineTo(-4, 6);
    path.close();
    
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(TezhipBorderPainter oldDelegate) => oldDelegate.color != color || oldDelegate.isFull != isFull;
}

/// A sophisticated 8-pointed star shape for chapter numbers, 
/// blending Moroccan Zellij with modern symmetry.
class ZellijNumberShapePainter extends CustomPainter {
  final Color color;
  ZellijNumberShapePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final innerRadius = radius * 0.75;
    
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final angle = (i * 22.5) * math.pi / 180;
      final r = i % 2 == 0 ? radius : innerRadius;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Gradient fill for depth
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          color,
          Color.from(
            alpha: color.a,
            red: (color.r - 0.04).clamp(0, 1),
            green: color.g,
            blue: (color.b + 0.08).clamp(0, 1),
          )
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(path, paint);
    
    // Golden outline
    canvas.drawPath(
      path, 
      Paint()
        ..color = const Color(0xFFD4AF37).withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
    );
  }

  @override
  bool shouldRepaint(ZellijNumberShapePainter oldDelegate) => oldDelegate.color != color;
}

/// A professional Islamic Frame painter combining Ottoman Tezhip (floral/scroll)
/// and Moroccan geometric precision.
class IslamicOrnamentalFramePainter extends CustomPainter {
  final Color color;
  final double borderThickness;
  final Gradient? gradient;

  IslamicOrnamentalFramePainter({
    this.color = const Color(0xFFD4AF37),
    this.borderThickness = 1.0,
    this.gradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderThickness;

    if (gradient != null) {
      paint.shader = gradient!.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      paint.color = Colors.white; // Reset color to white when using shader
    }

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));

    // Outer refined border
    canvas.drawRRect(rrect, paint);

    // Inner secondary border for a "layered" manuscript feel
    final innerRRect = RRect.fromRectAndRadius(
      rect.deflate(8),
      const Radius.circular(16),
    );
    canvas.drawRRect(innerRRect, paint..strokeWidth = 0.5);

    // Decorative Tezhip Corner Motifs
    _drawComplexCorner(canvas, size, 0, 0, 0);
    _drawComplexCorner(canvas, size, size.width, 0, math.pi / 2);
    _drawComplexCorner(canvas, size, size.width, size.height, math.pi);
    _drawComplexCorner(canvas, size, 0, size.height, -math.pi / 2);

    // Side embellishments (Maghrebi style)
    _drawSideEmbellishment(canvas, size, size.width / 2, 0, 0); // Top
    _drawSideEmbellishment(canvas, size, size.width / 2, size.height, math.pi); // Bottom
  }

  void _drawComplexCorner(Canvas canvas, Size size, double x, double y, double rotation) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);

    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path();
    // Elegant interlocking "S" curves (Rumi style)
    path.moveTo(12, 35);
    path.quadraticBezierTo(12, 12, 35, 12);
    
    path.moveTo(8, 20);
    path.cubicTo(8, 8, 8, 8, 20, 8);
    
    // Small ornamental leaf/dot
    canvas.drawCircle(const Offset(8, 8), 2, Paint()..color = color);
    canvas.drawPath(path, p);
    
    canvas.restore();
  }

  void _drawSideEmbellishment(Canvas canvas, Size size, double x, double y, double rotation) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(rotation);

    final p = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    // A small elegant diamond/star motif in the center of the sides
    final path = Path();
    path.moveTo(0, 4);
    path.lineTo(4, 8);
    path.lineTo(0, 12);
    path.lineTo(-4, 8);
    path.close();

    canvas.drawPath(path, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(IslamicOrnamentalFramePainter oldDelegate) => 
      oldDelegate.color != color || oldDelegate.borderThickness != borderThickness;
}

class TinyStarPainter extends CustomPainter {
  final Color color;
  TinyStarPainter({this.color = const Color(0xFFD4AF37)});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    
    // A more delicate 4-pointed sparkle
    final path = Path();
    path.moveTo(center.dx, 0);
    path.quadraticBezierTo(center.dx * 1.1, center.dy * 0.9, size.width, center.dy);
    path.quadraticBezierTo(center.dx * 1.1, center.dy * 1.1, center.dx, size.height);
    path.quadraticBezierTo(center.dx * 0.9, center.dy * 1.1, 0, center.dy);
    path.quadraticBezierTo(center.dx * 0.9, center.dy * 0.9, center.dx, 0);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(TinyStarPainter oldDelegate) => oldDelegate.color != color;
}
