// Flutter imports:
import 'package:flutter/material.dart';

class ScannerBoldCornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final cornerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    // Define the scanning rectangle
    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: size.width,
      height: size.height,
    );

    // Draw normal borders of the rectangle
    canvas.drawRect(rect, paint);

    // Draw bold corners
    const cornerLength = 45.0;

    // Top-left corner
    canvas.drawLine(
      rect.topLeft,
      Offset(rect.topLeft.dx + cornerLength, rect.topLeft.dy),
      cornerPaint,
    );
    canvas.drawLine(
      rect.topLeft,
      Offset(rect.topLeft.dx, rect.topLeft.dy + cornerLength),
      cornerPaint,
    );

    // Top-right corner
    canvas.drawLine(
      rect.topRight,
      Offset(rect.topRight.dx - cornerLength, rect.topRight.dy),
      cornerPaint,
    );
    canvas.drawLine(
      rect.topRight,
      Offset(rect.topRight.dx, rect.topRight.dy + cornerLength),
      cornerPaint,
    );

    // Bottom-left corner
    canvas.drawLine(
      rect.bottomLeft,
      Offset(rect.bottomLeft.dx + cornerLength, rect.bottomLeft.dy),
      cornerPaint,
    );
    canvas.drawLine(
      rect.bottomLeft,
      Offset(rect.bottomLeft.dx, rect.bottomLeft.dy - cornerLength),
      cornerPaint,
    );

    // Bottom-right corner
    canvas.drawLine(
      rect.bottomRight,
      Offset(rect.bottomRight.dx - cornerLength, rect.bottomRight.dy),
      cornerPaint,
    );
    canvas.drawLine(
      rect.bottomRight,
      Offset(rect.bottomRight.dx, rect.bottomRight.dy - cornerLength),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
