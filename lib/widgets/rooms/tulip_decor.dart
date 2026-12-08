import 'package:flutter/material.dart';

import '../../models/room_type.dart';

/// Decoración ambiental de tulipanes para las paredes y esquinas de cada habitación.
class TulipDecorLayer extends StatelessWidget {
  const TulipDecorLayer({
    super.key,
    required this.room,
  });

  final RoomType room;

  @override
  Widget build(BuildContext context) {
    final (Color petalPrimary, Color petalSecondary, Color stemColor) =
        switch (room) {
      RoomType.kitchen => (
          const Color(0xFFF078A8),
          const Color(0xFFFF8A65),
          const Color(0xFF66BB6A),
        ),
      RoomType.bathroom => (
          const Color(0xFFF48FB1),
          const Color(0xFFFFFFFF),
          const Color(0xFF4DB6AC),
        ),
      RoomType.lab => (
          const Color(0xFFBA68C8),
          const Color(0xFFF48FB1),
          const Color(0xFF81C784),
        ),
      RoomType.bedroom => (
          const Color(0xFFF06292),
          const Color(0xFFCE93D8),
          const Color(0xFF66BB6A),
        ),
      RoomType.playroom => (
          const Color(0xFFFF7043),
          const Color(0xFFFFCA28),
          const Color(0xFF43A047),
        ),
    };

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Papel tapiz sutil con patrón de tulipanes.
          CustomPaint(
            painter: _TulipWallpaperPainter(
              petalColor: petalPrimary.withValues(alpha: 0.14),
              stemColor: stemColor.withValues(alpha: 0.14),
            ),
          ),

          // Macetas con tulipanes en las esquinas sobre el suelo.
          Positioned(
            left: 14,
            bottom: 142,
            child: _TulipPot(
              petalPrimary: petalPrimary,
              petalSecondary: petalSecondary,
              stemColor: stemColor,
            ),
          ),
          Positioned(
            right: 14,
            bottom: 142,
            child: _TulipPot(
              petalPrimary: petalSecondary == Colors.white
                  ? petalPrimary
                  : petalSecondary,
              petalSecondary: petalPrimary,
              stemColor: stemColor,
              mirrored: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _TulipWallpaperPainter extends CustomPainter {
  const _TulipWallpaperPainter({
    required this.petalColor,
    required this.stemColor,
  });

  final Color petalColor;
  final Color stemColor;

  @override
  void paint(Canvas canvas, Size size) {
    const stepX = 86.0;
    const stepY = 96.0;
    final stemPaint = Paint()
      ..color = stemColor
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final petalPaint = Paint()..color = petalColor;

    for (var row = 0; row * stepY < size.height - 150; row++) {
      final offsetX = row.isOdd ? stepX * 0.5 : 0.0;
      for (var col = -1; col * stepX < size.width + stepX; col++) {
        final cx = col * stepX + offsetX + 24;
        final cy = row * stepY + 120;
        _drawMiniTulip(canvas, Offset(cx, cy), petalPaint, stemPaint);
      }
    }
  }

  void _drawMiniTulip(
    Canvas canvas,
    Offset center,
    Paint petalPaint,
    Paint stemPaint,
  ) {
    canvas.drawLine(
      Offset(center.dx, center.dy + 6),
      Offset(center.dx, center.dy + 22),
      stemPaint,
    );
    final leaf = Path()
      ..moveTo(center.dx, center.dy + 19)
      ..quadraticBezierTo(
        center.dx + 8,
        center.dy + 13,
        center.dx + 10,
        center.dy + 19,
      );
    canvas.drawPath(leaf, stemPaint);

    final head = Path()
      ..moveTo(center.dx - 7, center.dy)
      ..lineTo(center.dx - 4, center.dy - 7)
      ..lineTo(center.dx, center.dy - 2)
      ..lineTo(center.dx + 4, center.dy - 7)
      ..lineTo(center.dx + 7, center.dy)
      ..quadraticBezierTo(center.dx, center.dy + 9, center.dx - 7, center.dy)
      ..close();
    canvas.drawPath(head, petalPaint);
  }

  @override
  bool shouldRepaint(covariant _TulipWallpaperPainter oldDelegate) {
    return oldDelegate.petalColor != petalColor ||
        oldDelegate.stemColor != stemColor;
  }
}

class _TulipPot extends StatelessWidget {
  const _TulipPot({
    required this.petalPrimary,
    required this.petalSecondary,
    required this.stemColor,
    this.mirrored = false,
  });

  final Color petalPrimary;
  final Color petalSecondary;
  final Color stemColor;
  final bool mirrored;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: mirrored ? -1 : 1,
      child: CustomPaint(
        size: const Size(64, 86),
        painter: _TulipPotPainter(
          petalPrimary: petalPrimary,
          petalSecondary: petalSecondary,
          stemColor: stemColor,
        ),
      ),
    );
  }
}

class _TulipPotPainter extends CustomPainter {
  const _TulipPotPainter({
    required this.petalPrimary,
    required this.petalSecondary,
    required this.stemColor,
  });

  final Color petalPrimary;
  final Color petalSecondary;
  final Color stemColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = stemColor
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Tallos
    canvas.drawLine(const Offset(24, 58), const Offset(19, 26), stemPaint);
    canvas.drawLine(const Offset(32, 58), const Offset(33, 18), stemPaint);
    canvas.drawLine(const Offset(40, 58), const Offset(47, 29), stemPaint);

    // Hojas laterales
    final leafPaint = Paint()..color = stemColor.withValues(alpha: 0.85);
    final leftLeaf = Path()
      ..moveTo(27, 58)
      ..quadraticBezierTo(8, 42, 13, 33)
      ..quadraticBezierTo(22, 42, 30, 58)
      ..close();
    final rightLeaf = Path()
      ..moveTo(37, 58)
      ..quadraticBezierTo(56, 44, 51, 35)
      ..quadraticBezierTo(43, 44, 34, 58)
      ..close();
    canvas.drawPath(leftLeaf, leafPaint);
    canvas.drawPath(rightLeaf, leafPaint);

    // Flores de tulipán
    _drawTulipHead(canvas, const Offset(19, 23), 0.9, petalSecondary);
    _drawTulipHead(canvas, const Offset(47, 26), 0.85, petalSecondary);
    _drawTulipHead(canvas, const Offset(33, 16), 1.05, petalPrimary);

    // Maceta pastel
    final potPath = Path()
      ..moveTo(15, 57)
      ..lineTo(49, 57)
      ..lineTo(44, 83)
      ..lineTo(20, 83)
      ..close();
    canvas.drawPath(potPath, Paint()..color = const Color(0xFFFFE0B2));
    canvas.drawPath(
      potPath,
      Paint()
        ..color = const Color(0xFFD7A97C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 53, 40, 7),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFFCC80),
    );
  }

  void _drawTulipHead(
    Canvas canvas,
    Offset center,
    double scale,
    Color color,
  ) {
    final w = 13.0 * scale;
    final h = 14.0 * scale;
    final path = Path()
      ..moveTo(center.dx - w * 0.65, center.dy - h * 0.2)
      ..lineTo(center.dx - w * 0.45, center.dy - h * 0.85)
      ..lineTo(center.dx - w * 0.1, center.dy - h * 0.45)
      ..lineTo(center.dx, center.dy - h * 0.95)
      ..lineTo(center.dx + w * 0.1, center.dy - h * 0.45)
      ..lineTo(center.dx + w * 0.45, center.dy - h * 0.85)
      ..lineTo(center.dx + w * 0.65, center.dy - h * 0.2)
      ..quadraticBezierTo(
        center.dx,
        center.dy + h * 0.75,
        center.dx - w * 0.65,
        center.dy - h * 0.2,
      )
      ..close();

    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _TulipPotPainter oldDelegate) {
    return oldDelegate.petalPrimary != petalPrimary ||
        oldDelegate.petalSecondary != petalSecondary ||
        oldDelegate.stemColor != stemColor;
  }
}
