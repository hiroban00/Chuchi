import 'package:flutter/material.dart';

import '../../models/clothing_item.dart';

/// Dibuja una capa vectorial alineada con ChuchiFallbackPainter
/// cuando aún no existe el archivo PNG en assets/images/clothes/.
class ClothingFallbackLayer extends StatelessWidget {
  const ClothingFallbackLayer({
    super.key,
    required this.item,
  });

  final ClothingItem item;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ClothingFallbackPainter(item: item),
    );
  }
}

class _ClothingFallbackPainter extends CustomPainter {
  const _ClothingFallbackPainter({required this.item});

  final ClothingItem item;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    switch (item.slot) {
      case ClothingSlot.hat:
        _paintHat(canvas, w, h, cx);
      case ClothingSlot.glasses:
        _paintGlasses(canvas, w, h, cx);
      case ClothingSlot.shirt:
        _paintShirt(canvas, w, h, cx);
      case ClothingSlot.suit:
        _paintSuit(canvas, w, h, cx);
      case ClothingSlot.accessory:
        _paintAccessory(canvas, w, h, cx);
    }
  }

  void _paintHat(Canvas canvas, double w, double h, double cx) {
    final paint = Paint()..color = item.primaryColor;
    if (item.id == 'hat_crown') {
      final crown = Path()
        ..moveTo(cx - w * 0.14, h * 0.21)
        ..lineTo(cx - w * 0.16, h * 0.09)
        ..lineTo(cx - w * 0.06, h * 0.15)
        ..lineTo(cx, h * 0.06)
        ..lineTo(cx + w * 0.06, h * 0.15)
        ..lineTo(cx + w * 0.16, h * 0.09)
        ..lineTo(cx + w * 0.14, h * 0.21)
        ..close();
      canvas.drawPath(crown, paint);
      canvas.drawPath(
        crown,
        Paint()
          ..color = const Color(0xFFF57F17)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        Offset(cx, h * 0.15),
        w * 0.02,
        Paint()..color = const Color(0xFFEC407A),
      );
      return;
    }

    if (item.id == 'hat_cap') {
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(cx, h * 0.21),
          width: w * 0.34,
          height: h * 0.20,
        ),
        3.14,
        3.14,
        true,
        paint,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - w * 0.04, h * 0.185, w * 0.26, h * 0.045),
          const Radius.circular(10),
        ),
        Paint()..color = const Color(0xFFC2185B),
      );
      return;
    }

    // Beanie
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(cx, h * 0.21),
        width: w * 0.34,
        height: h * 0.22,
      ),
      3.14,
      3.14,
      true,
      paint,
    );
    canvas.drawCircle(
      Offset(cx, h * 0.085),
      w * 0.045,
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.205),
          width: w * 0.36,
          height: h * 0.055,
        ),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
  }

  void _paintGlasses(Canvas canvas, double w, double h, double cx) {
    final framePaint = Paint()
      ..color = item.primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;

    final leftCenter = Offset(cx - w * 0.11, h * 0.34);
    final rightCenter = Offset(cx + w * 0.11, h * 0.34);

    if (item.id == 'glasses_sunglasses') {
      final lensPaint = Paint()..color = const Color(0xDD212121);
      final leftLens = RRect.fromRectAndRadius(
        Rect.fromCenter(center: leftCenter, width: w * 0.14, height: h * 0.08),
        const Radius.circular(8),
      );
      final rightLens = RRect.fromRectAndRadius(
        Rect.fromCenter(center: rightCenter, width: w * 0.14, height: h * 0.08),
        const Radius.circular(8),
      );
      canvas.drawRRect(leftLens, lensPaint);
      canvas.drawRRect(rightLens, lensPaint);
      canvas.drawRRect(leftLens, framePaint);
      canvas.drawRRect(rightLens, framePaint);
    } else {
      canvas.drawCircle(leftCenter, w * 0.065, framePaint);
      canvas.drawCircle(rightCenter, w * 0.065, framePaint);
    }

    canvas.drawLine(
      Offset(cx - w * 0.04, h * 0.34),
      Offset(cx + w * 0.04, h * 0.34),
      framePaint,
    );
  }

  void _paintShirt(Canvas canvas, double w, double h, double cx) {
    final rect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.65),
        width: w * 0.56,
        height: h * 0.26,
      ),
      topLeft: Radius.circular(w * 0.14),
      topRight: Radius.circular(w * 0.14),
      bottomLeft: Radius.circular(w * 0.18),
      bottomRight: Radius.circular(w * 0.18),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = item.primaryColor.withValues(alpha: 0.9),
    );
    if (item.id == 'shirt_striped') {
      final stripePaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.75)
        ..strokeWidth = 5;
      for (final dy in [0.58, 0.65, 0.72]) {
        canvas.drawLine(
          Offset(cx - w * 0.24, h * dy),
          Offset(cx + w * 0.24, h * dy),
          stripePaint,
        );
      }
    }
  }

  void _paintSuit(Canvas canvas, double w, double h, double cx) {
    final rect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.66),
        width: w * 0.60,
        height: h * 0.32,
      ),
      topLeft: Radius.circular(w * 0.16),
      topRight: Radius.circular(w * 0.16),
      bottomLeft: Radius.circular(w * 0.22),
      bottomRight: Radius.circular(w * 0.22),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = item.primaryColor.withValues(alpha: 0.92),
    );

    if (item.id == 'suit_superhero') {
      final emblem = Path()
        ..moveTo(cx, h * 0.57)
        ..lineTo(cx + w * 0.08, h * 0.63)
        ..lineTo(cx, h * 0.71)
        ..lineTo(cx - w * 0.08, h * 0.63)
        ..close();
      canvas.drawPath(emblem, Paint()..color = const Color(0xFFFFCA28));
    } else if (item.id == 'suit_pajamas') {
      // Pequeños tulipanes en el pijama
      final dotPaint = Paint()..color = Colors.white.withValues(alpha: 0.9);
      for (final pos in [
        Offset(cx - w * 0.14, h * 0.59),
        Offset(cx + w * 0.14, h * 0.59),
        Offset(cx, h * 0.68),
        Offset(cx - w * 0.13, h * 0.74),
        Offset(cx + w * 0.13, h * 0.74),
      ]) {
        canvas.drawCircle(pos, w * 0.025, dotPaint);
      }
    }
  }

  void _paintAccessory(Canvas canvas, double w, double h, double cx) {
    final paint = Paint()..color = item.primaryColor;
    if (item.id == 'acc_bowtie') {
      final left = Path()
        ..moveTo(cx, h * 0.52)
        ..lineTo(cx - w * 0.10, h * 0.47)
        ..lineTo(cx - w * 0.10, h * 0.57)
        ..close();
      final right = Path()
        ..moveTo(cx, h * 0.52)
        ..lineTo(cx + w * 0.10, h * 0.47)
        ..lineTo(cx + w * 0.10, h * 0.57)
        ..close();
      canvas.drawPath(left, paint);
      canvas.drawPath(right, paint);
      canvas.drawCircle(Offset(cx, h * 0.52), w * 0.024, paint);
      return;
    }

    // Bufanda
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, h * 0.52),
          width: w * 0.44,
          height: h * 0.075,
        ),
        const Radius.circular(14),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + w * 0.07, h * 0.52, w * 0.085, h * 0.16),
        const Radius.circular(10),
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ClothingFallbackPainter oldDelegate) {
    return oldDelegate.item.id != item.id;
  }
}
