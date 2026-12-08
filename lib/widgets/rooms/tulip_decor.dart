import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/room_type.dart';

/// Decoración ambiental de tulipanes (con modo navideño opcional) para cada habitación.
class TulipDecorLayer extends StatefulWidget {
  const TulipDecorLayer({
    super.key,
    required this.room,
    this.christmasMode = false,
  });

  final RoomType room;
  final bool christmasMode;

  @override
  State<TulipDecorLayer> createState() => _TulipDecorLayerState();
}

class _TulipDecorLayerState extends State<TulipDecorLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snowController;

  @override
  void initState() {
    super.initState();
    _snowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    );
    if (widget.christmasMode) {
      _snowController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant TulipDecorLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.christmasMode && !_snowController.isAnimating) {
      _snowController.repeat();
    } else if (!widget.christmasMode && _snowController.isAnimating) {
      _snowController.stop();
    }
  }

  @override
  void dispose() {
    _snowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (Color petalPrimary, Color petalSecondary, Color stemColor) =
        widget.christmasMode
            ? (
                const Color(0xFFD32F2F),
                const Color(0xFFFFCA28),
                const Color(0xFF2E7D32),
              )
            : switch (widget.room) {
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

          // Guirnalda de luces navideñas y copos suaves si Navidad está activa.
          if (widget.christmasMode) ...[
            Positioned(
              top: 128,
              left: 0,
              right: 0,
              height: 46,
              child: CustomPaint(
                painter: _ChristmasGarlandPainter(phase: _snowController),
              ),
            ),
            AnimatedBuilder(
              animation: _snowController,
              builder: (_, __) => CustomPaint(
                painter: _SnowfallPainter(progress: _snowController.value),
              ),
            ),
          ],

          // Macetas con tulipanes (rojos/dorados festivos en Navidad) en las esquinas.
          Positioned(
            left: 14,
            bottom: 142,
            child: _TulipPot(
              petalPrimary: petalPrimary,
              petalSecondary: petalSecondary,
              stemColor: stemColor,
              festive: widget.christmasMode,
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
              festive: widget.christmasMode,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChristmasGarlandPainter extends CustomPainter {
  _ChristmasGarlandPainter({required this.phase}) : super(repaint: phase);

  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final pinePaint = Paint()
      ..color = const Color(0xFF2E7D32)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..strokeCap = StrokeCap.round;

    const swags = 3;
    final swagWidth = size.width / swags;
    final path = Path();
    for (var i = 0; i < swags; i++) {
      final startX = i * swagWidth;
      final endX = (i + 1) * swagWidth;
      final midX = (startX + endX) * 0.5;
      if (i == 0) path.moveTo(startX, 8);
      path.quadraticBezierTo(midX, 34, endX, 8);
    }
    canvas.drawPath(path, pinePaint);

    const bulbColors = [
      Color(0xFFE53935),
      Color(0xFFFFCA28),
      Color(0xFF42A5F5),
      Color(0xFFF06292),
    ];

    const totalBulbs = 12;
    for (var i = 0; i <= totalBulbs; i++) {
      final t = i / totalBulbs;
      final x = t * size.width;
      final localT = (i % 4) / 4.0;
      final y = 8 + sin(localT * pi) * 20;
      final color = bulbColors[i % bulbColors.length];
      final pulse = 0.65 + 0.35 * sin((phase.value * 2 * pi) + i);

      canvas.drawCircle(
        Offset(x, y + 4),
        7,
        Paint()..color = color.withValues(alpha: 0.25 * pulse),
      );
      canvas.drawCircle(
        Offset(x, y + 4),
        4,
        Paint()..color = color.withValues(alpha: 0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChristmasGarlandPainter oldDelegate) => false;
}

class _SnowfallPainter extends CustomPainter {
  const _SnowfallPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.65);
    const count = 18;
    for (var i = 0; i < count; i++) {
      final seedX = ((i * 73 + 19) % 100) / 100.0;
      final seedY = ((i * 41 + 7) % 100) / 100.0;
      final speed = 1.0 + (i % 3) * 0.35;
      final y = ((seedY + progress * speed) % 1.0) * (size.height - 150);
      final x = seedX * size.width + sin(progress * 2 * pi + i) * 10;
      final radius = 2.0 + (i % 3) * 1.1;
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter oldDelegate) {
    return oldDelegate.progress != progress;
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
    this.festive = false,
  });

  final Color petalPrimary;
  final Color petalSecondary;
  final Color stemColor;
  final bool mirrored;
  final bool festive;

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
          festive: festive,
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
    required this.festive,
  });

  final Color petalPrimary;
  final Color petalSecondary;
  final Color stemColor;
  final bool festive;

  @override
  void paint(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = stemColor
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(24, 58), const Offset(19, 26), stemPaint);
    canvas.drawLine(const Offset(32, 58), const Offset(33, 18), stemPaint);
    canvas.drawLine(const Offset(40, 58), const Offset(47, 29), stemPaint);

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

    _drawTulipHead(canvas, const Offset(19, 23), 0.9, petalSecondary);
    _drawTulipHead(canvas, const Offset(47, 26), 0.85, petalSecondary);
    _drawTulipHead(canvas, const Offset(33, 16), 1.05, petalPrimary);

    // Maceta pastel (o roja navideña con cinta dorada si Navidad está activa).
    final potPath = Path()
      ..moveTo(15, 57)
      ..lineTo(49, 57)
      ..lineTo(44, 83)
      ..lineTo(20, 83)
      ..close();
    canvas.drawPath(
      potPath,
      Paint()
        ..color = festive
            ? const Color(0xFFC62828)
            : const Color(0xFFFFE0B2),
    );
    canvas.drawPath(
      potPath,
      Paint()
        ..color = festive
            ? const Color(0xFFFFCA28)
            : const Color(0xFFD7A97C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(12, 53, 40, 7),
        const Radius.circular(4),
      ),
      Paint()
        ..color = festive
            ? const Color(0xFFFFD54F)
            : const Color(0xFFFFCC80),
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
        oldDelegate.stemColor != stemColor ||
        oldDelegate.festive != festive;
  }
}
