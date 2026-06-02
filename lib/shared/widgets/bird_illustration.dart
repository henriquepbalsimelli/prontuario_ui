import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

class BirdIllustration extends StatelessWidget {
  const BirdIllustration({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BirdPainter()),
    );
  }
}

class _BirdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bodyPaint = Paint()..color = surfaceStrong;
    final wingPaint = Paint()..color = primaryBrown;
    final beakPaint = Paint()..color = successBorder;
    final eyePaint = Paint()..color = primaryBrownDark;
    final branchPaint = Paint()
      ..color = nudeTextMuted
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.18, size.height * 0.76),
      Offset(size.width * 0.82, size.height * 0.76),
      branchPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.46, size.height * 0.46),
        width: size.width * 0.48,
        height: size.height * 0.38,
      ),
      bodyPaint,
    );

    final wing = Path()
      ..moveTo(size.width * 0.42, size.height * 0.40)
      ..quadraticBezierTo(
        size.width * 0.54,
        size.height * 0.34,
        size.width * 0.60,
        size.height * 0.48,
      )
      ..quadraticBezierTo(
        size.width * 0.50,
        size.height * 0.60,
        size.width * 0.38,
        size.height * 0.54,
      )
      ..close();
    canvas.drawPath(wing, wingPaint);

    canvas.drawCircle(
      Offset(size.width * 0.66, size.height * 0.34),
      size.width * 0.12,
      bodyPaint,
    );

    final beak = Path()
      ..moveTo(size.width * 0.77, size.height * 0.34)
      ..lineTo(size.width * 0.88, size.height * 0.30)
      ..lineTo(size.width * 0.78, size.height * 0.39)
      ..close();
    canvas.drawPath(beak, beakPaint);

    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.32),
      size.width * 0.018,
      eyePaint,
    );

    canvas.drawLine(
      Offset(size.width * 0.40, size.height * 0.62),
      Offset(size.width * 0.38, size.height * 0.76),
      branchPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.51, size.height * 0.62),
      Offset(size.width * 0.53, size.height * 0.76),
      branchPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
