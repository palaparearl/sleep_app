import 'package:flutter/material.dart';

class PahingAppLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const PahingAppLogo({
    super.key,
    this.size = 120,
    this.showText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(size, size),
          painter: _LogoPainter(),
        ),
        if (showText) ...[
          const SizedBox(height: 12),
          Text(
            'PahingApp',
            style: TextStyle(
              fontSize: size * 0.2,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF5E35B1),
              letterSpacing: 1.2,
            ),
          ),
          Text(
            'Sleep Diary',
            style: TextStyle(
              fontSize: size * 0.12,
              color: Colors.grey[600],
              letterSpacing: 0.8,
            ),
          ),
        ],
      ],
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = const Color(0xFF5E35B1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.95, bgPaint);

    // Moon crescent
    final moonPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final moonPath = Path();
    final moonCenter = Offset(center.dx + radius * 0.15, center.dy);
    final moonRadius = radius * 0.55;

    // Outer arc (right side of moon)
    moonPath.addArc(
      Rect.fromCircle(center: moonCenter, radius: moonRadius),
      -1.2,
      2.4,
    );

    // Inner arc (creates crescent)
    final innerCenter = Offset(moonCenter.dx - radius * 0.15, moonCenter.dy);
    moonPath.arcTo(
      Rect.fromCircle(center: innerCenter, radius: moonRadius * 0.85),
      1.2,
      -2.4,
      false,
    );

    canvas.drawPath(moonPath, moonPaint);

    // Stars
    final starPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;

    final stars = [
      (Offset(center.dx - radius * 0.35, center.dy - radius * 0.5), radius * 0.08),
      (Offset(center.dx - radius * 0.45, center.dy - radius * 0.2), radius * 0.06),
      (Offset(center.dx - radius * 0.5, center.dy + radius * 0.15), radius * 0.07),
      (Offset(center.dx - radius * 0.4, center.dy + radius * 0.5), radius * 0.05),
    ];

    for (final star in stars) {
      canvas.drawCircle(star.$1, star.$2, starPaint);
    }

    // Zzz symbols
    final zPaint = Paint()
      ..color = const Color(0xFFB39DDB).withOpacity(0.8)
      ..style = PaintingStyle.fill;

    final textPainter1 = TextPainter(
      text: TextSpan(
        text: 'Z',
        style: TextStyle(
          fontSize: radius * 0.35,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFB39DDB).withOpacity(0.8),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter1.layout();
    textPainter1.paint(
      canvas,
      Offset(center.dx + radius * 0.5, center.dy - radius * 0.4),
    );

    final textPainter2 = TextPainter(
      text: TextSpan(
        text: 'Z',
        style: TextStyle(
          fontSize: radius * 0.28,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFB39DDB).withOpacity(0.6),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter2.layout();
    textPainter2.paint(
      canvas,
      Offset(center.dx + radius * 0.6, center.dy - radius * 0.1),
    );

    final textPainter3 = TextPainter(
      text: TextSpan(
        text: 'Z',
        style: TextStyle(
          fontSize: radius * 0.21,
          fontWeight: FontWeight.bold,
          color: const Color(0xFFB39DDB).withOpacity(0.4),
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter3.layout();
    textPainter3.paint(
      canvas,
      Offset(center.dx + radius * 0.68, center.dy + radius * 0.1),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
