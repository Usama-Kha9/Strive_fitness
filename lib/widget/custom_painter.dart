import 'dart:math' as math;

import 'package:flutter/material.dart';

class WeightDialPainter extends CustomPainter {
  final int weight;
  final Color color;

  WeightDialPainter(this.weight, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius - 4, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (weight / 25) * 2 * math.pi * 0.75;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 4),
      -math.pi * 0.65,
      sweepAngle,
      false,
      progressPaint,
    );

    // Tick marks
    for (int i = 0; i <= 20; i++) {
      final angle = -math.pi * 0.65 + (i / 20) * math.pi * 1.5;
      final isLongTick = i % 5 == 0;
      
      final startRadius = isLongTick ? radius - 14 : radius - 10;
      final startPoint = Offset(
        center.dx + startRadius * math.cos(angle),
        center.dy + startRadius * math.sin(angle),
      );
      final endPoint = Offset(
        center.dx + (radius - 4) * math.cos(angle),
        center.dy + (radius - 4) * math.sin(angle),
      );

      final tickPaint = Paint()
        ..color = color
        ..strokeWidth = isLongTick ? 2 : 1.5;
      canvas.drawLine(startPoint, endPoint, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}