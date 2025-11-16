import 'dart:math' as math;

import 'package:flutter/material.dart';

class SetProgressPainter extends CustomPainter {
  final int currentSet;
  final int totalSets;
  final int currentRep;

  SetProgressPainter(this.currentSet, this.totalSets, this.currentRep);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = Colors.grey[800]!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawCircle(center, radius - 5, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFCDFF00), Color(0xFF90CC00)],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (currentRep / 10) * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 5),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );

    // Tick marks
    for (int i = 0; i < 30; i++) {
      final angle = (i / 30) * 2 * math.pi - math.pi / 2;
      final isActive = i < (currentRep * 3);

      final startPoint = Offset(
        center.dx + (radius - 18) * math.cos(angle),
        center.dy + (radius - 18) * math.sin(angle),
      );
      final endPoint = Offset(
        center.dx + (radius - 8) * math.cos(angle),
        center.dy + (radius - 8) * math.sin(angle),
      );

      final tickPaint = Paint()
        ..color = isActive ? const Color(0xFFCDFF00) : Colors.grey[700]!
        ..strokeWidth = 2.5;
      canvas.drawLine(startPoint, endPoint, tickPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class PowerChartPainter extends CustomPainter {
  final List<double> leftData;
  final List<double> rightData;

  PowerChartPainter(this.leftData, this.rightData);

  @override
  void paint(Canvas canvas, Size size) {
    // Draw grid lines
    final gridPaint = Paint()
      ..color = Colors.grey[800]!
      ..strokeWidth = 0.5;

    // Vertical grid lines
    for (int i = 0; i <= 20; i++) {
      final x = (i / 20) * size.width;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // Horizontal grid lines
    for (int i = 0; i <= 8; i++) {
      final y = (i / 8) * size.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw center line
    final centerPaint = Paint()
      ..color = Colors.grey[700]!
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      centerPaint,
    );

    // Create gradient paints
    final leftPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.centerLeft,
        colors: [
          const Color(0xFFCDFF00).withOpacity(0.7),
          const Color(0xFFCDFF00).withOpacity(0.3),
          const Color(0xFFCDFF00).withOpacity(0.1),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height / 2))
      ..style = PaintingStyle.fill;

    final rightPaint = Paint()
      ..shader =
          LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFFD700).withOpacity(0.1),
              const Color(0xFFFFD700).withOpacity(0.3),
              const Color(0xFFFFD700).withOpacity(0.7),
            ],
          ).createShader(
            Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2),
          )
      ..style = PaintingStyle.fill;

    // Draw left power chart (top half)
    final leftPath = Path();
    leftPath.moveTo(0, size.height / 2);
    for (int i = 0; i < leftData.length; i++) {
      final x = (i / (leftData.length - 1)) * size.width;
      final y = size.height / 2 - (leftData[i] / 100) * (size.height / 2);
      leftPath.lineTo(x, y);
    }
    leftPath.lineTo(size.width, size.height / 2);
    leftPath.close();
    canvas.drawPath(leftPath, leftPaint);

    // Draw right power chart (bottom half)
    final rightPath = Path();
    rightPath.moveTo(0, size.height / 2);
    for (int i = 0; i < rightData.length; i++) {
      final x = (i / (rightData.length - 1)) * size.width;
      final y = size.height / 2 + (rightData[i] / 100) * (size.height / 2);
      rightPath.lineTo(x, y);
    }
    rightPath.lineTo(size.width, size.height / 2);
    rightPath.close();
    canvas.drawPath(rightPath, rightPaint);

    // Draw border lines for left chart
    final leftBorderPaint = Paint()
      ..color = const Color(0xFFCDFF00)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final leftBorderPath = Path();
    leftBorderPath.moveTo(0, size.height / 2);
    for (int i = 0; i < leftData.length; i++) {
      final x = (i / (leftData.length - 1)) * size.width;
      final y = size.height / 2 - (leftData[i] / 100) * (size.height / 2);
      leftBorderPath.lineTo(x, y);
    }
    canvas.drawPath(leftBorderPath, leftBorderPaint);

    // Draw border lines for right chart
    final rightBorderPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final rightBorderPath = Path();
    rightBorderPath.moveTo(0, size.height / 2);
    for (int i = 0; i < rightData.length; i++) {
      final x = (i / (rightData.length - 1)) * size.width;
      final y = size.height / 2 + (rightData[i] / 100) * (size.height / 2);
      rightBorderPath.lineTo(x, y);
    }
    canvas.drawPath(rightBorderPath, rightBorderPaint);

    // Draw time labels (11, 12, 13, 14, 15)
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (int i = 11; i <= 15; i++) {
      final textSpan = TextSpan(
        text: i.toString(),
        style: TextStyle(color: Colors.grey[600], fontSize: 10),
      );
      textPainter.text = textSpan;
      textPainter.layout();

      final x = ((i - 11) / 4) * size.width - textPainter.width / 2;
      final y = size.height / 2 - textPainter.height / 2;
      textPainter.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
