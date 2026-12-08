import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../models/chuchi_mood.dart';

/// Dibujo vectorial de respaldo inspirado en el peluche de Chuchi
/// mientras se colocan los sprites PNG definitivos en assets/images/chuchi/.
class ChuchiFallbackPainter extends CustomPainter {
  const ChuchiFallbackPainter({required this.mood});

  final ChuchiMood mood;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    final bodyPaint = Paint()..color = AppColors.chuchiBody;
    final shadePaint = Paint()..color = AppColors.chuchiShade;
    final wingPaint = Paint()..color = Colors.white;
    final wingStroke = Paint()
      ..color = const Color(0xFFE0E0E0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final outlinePaint = Paint()
      ..color = const Color(0xFFD9B2A8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Alitas blancas traseras visibles a los lados
    final leftWing = Path()
      ..moveTo(cx - w * 0.28, h * 0.42)
      ..quadraticBezierTo(cx - w * 0.47, h * 0.34, cx - w * 0.43, h * 0.52)
      ..quadraticBezierTo(cx - w * 0.38, h * 0.58, cx - w * 0.28, h * 0.52)
      ..close();
    final rightWing = Path()
      ..moveTo(cx + w * 0.28, h * 0.42)
      ..quadraticBezierTo(cx + w * 0.47, h * 0.34, cx + w * 0.43, h * 0.52)
      ..quadraticBezierTo(cx + w * 0.38, h * 0.58, cx + w * 0.28, h * 0.52)
      ..close();
    canvas.drawPath(leftWing, wingPaint);
    canvas.drawPath(leftWing, wingStroke);
    canvas.drawPath(rightWing, wingPaint);
    canvas.drawPath(rightWing, wingStroke);

    // Orejas redondeadas con interior rosa
    _drawEar(canvas, Offset(cx - w * 0.22, h * 0.21), w * 0.095, bodyPaint,
        outlinePaint);
    _drawEar(canvas, Offset(cx + w * 0.22, h * 0.21), w * 0.095, bodyPaint,
        outlinePaint);

    // Patitas inferiores
    final footPaint = Paint()..color = AppColors.chuchiSnout;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.19, h * 0.84),
        width: w * 0.14,
        height: h * 0.09,
      ),
      bodyPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.19, h * 0.855),
        width: w * 0.09,
        height: h * 0.045,
      ),
      footPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.19, h * 0.84),
        width: w * 0.14,
        height: h * 0.09,
      ),
      bodyPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.19, h * 0.855),
        width: w * 0.09,
        height: h * 0.045,
      ),
      footPaint,
    );

    // Cuerpo regordete principal (forma pera suave)
    final bodyRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(cx, h * 0.52),
        width: w * 0.64,
        height: h * 0.66,
      ),
      topLeft: Radius.circular(w * 0.32),
      topRight: Radius.circular(w * 0.32),
      bottomLeft: Radius.circular(w * 0.28),
      bottomRight: Radius.circular(w * 0.28),
    );
    canvas.drawRRect(bodyRect, bodyPaint);
    canvas.drawRRect(bodyRect, outlinePaint);

    // Sombra suave inferior
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, h * 0.78),
        width: w * 0.42,
        height: h * 0.09,
      ),
      shadePaint..color = AppColors.chuchiShade.withValues(alpha: 0.35),
    );

    // Ojos según estado de ánimo
    _drawEyes(canvas, w, h, cx);

    // Hocico coral de cerdito
    final snoutRect = Rect.fromCenter(
      center: Offset(cx, h * 0.42),
      width: w * 0.22,
      height: h * 0.115,
    );
    canvas.drawOval(snoutRect, Paint()..color = AppColors.chuchiSnout);
    canvas.drawOval(
      snoutRect,
      Paint()
        ..color = const Color(0xFFE08364)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Orificios nasales
    final nostrilPaint = Paint()..color = const Color(0xFF9E4B35);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.036, h * 0.42),
        width: w * 0.022,
        height: h * 0.034,
      ),
      nostrilPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.036, h * 0.42),
        width: w * 0.022,
        height: h * 0.034,
      ),
      nostrilPaint,
    );

    // Boca extra si está comiendo o hambriento
    if (mood == ChuchiMood.eating) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx, h * 0.505),
          width: w * 0.09,
          height: h * 0.06,
        ),
        Paint()..color = const Color(0xFF8C2F39),
      );
    } else if (mood == ChuchiMood.hungry || mood == ChuchiMood.sick) {
      final mouth = Path()
        ..moveTo(cx - w * 0.05, h * 0.51)
        ..quadraticBezierTo(cx, h * 0.485, cx + w * 0.05, h * 0.51);
      canvas.drawPath(
        mouth,
        Paint()
          ..color = AppColors.chuchiEye
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round,
      );
    }

    // Corazón rosa sostenido por sus bracitos
    final heartCenter = Offset(cx, h * 0.64);
    final hw = w * 0.32;
    final hh = h * 0.22;
    final heart = Path()
      ..moveTo(heartCenter.dx, heartCenter.dy + hh * 0.48)
      ..cubicTo(
        heartCenter.dx - hw * 0.65,
        heartCenter.dy + hh * 0.05,
        heartCenter.dx - hw * 0.55,
        heartCenter.dy - hh * 0.55,
        heartCenter.dx,
        heartCenter.dy - hh * 0.22,
      )
      ..cubicTo(
        heartCenter.dx + hw * 0.55,
        heartCenter.dy - hh * 0.55,
        heartCenter.dx + hw * 0.65,
        heartCenter.dy + hh * 0.05,
        heartCenter.dx,
        heartCenter.dy + hh * 0.48,
      )
      ..close();
    canvas.drawPath(heart, Paint()..color = AppColors.chuchiHeart);

    // Bracitos abrazando el corazón
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - w * 0.24, h * 0.59),
        width: w * 0.13,
        height: h * 0.10,
      ),
      bodyPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx + w * 0.24, h * 0.59),
        width: w * 0.13,
        height: h * 0.10,
      ),
      bodyPaint,
    );

    // Manchas sutiles si está sucio
    if (mood == ChuchiMood.dirty) {
      final dirtPaint = Paint()..color = const Color(0x88795548);
      canvas.drawCircle(Offset(cx - w * 0.18, h * 0.45), w * 0.035, dirtPaint);
      canvas.drawCircle(Offset(cx + w * 0.17, h * 0.50), w * 0.028, dirtPaint);
      canvas.drawCircle(Offset(cx - w * 0.10, h * 0.75), w * 0.032, dirtPaint);
    }
  }

  void _drawEar(
    Canvas canvas,
    Offset center,
    double radius,
    Paint outerPaint,
    Paint strokePaint,
  ) {
    canvas.drawCircle(center, radius, outerPaint);
    canvas.drawCircle(center, radius, strokePaint);
    canvas.drawCircle(
      center,
      radius * 0.55,
      Paint()..color = AppColors.chuchiEarInner,
    );
  }

  void _drawEyes(Canvas canvas, double w, double h, double cx) {
    final eyePaint = Paint()..color = AppColors.chuchiEye;
    final leftEye = Offset(cx - w * 0.11, h * 0.34);
    final rightEye = Offset(cx + w * 0.11, h * 0.34);

    if (mood == ChuchiMood.sleeping) {
      final sleepStroke = Paint()
        ..color = AppColors.chuchiEye
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (final eye in [leftEye, rightEye]) {
        final arc = Path()
          ..moveTo(eye.dx - w * 0.03, eye.dy)
          ..quadraticBezierTo(
            eye.dx,
            eye.dy + h * 0.025,
            eye.dx + w * 0.03,
            eye.dy,
          );
        canvas.drawPath(arc, sleepStroke);
      }
      return;
    }

    canvas.drawCircle(leftEye, w * 0.028, eyePaint);
    canvas.drawCircle(rightEye, w * 0.028, eyePaint);
    // Brillo tierno en los ojos
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      leftEye.translate(-w * 0.008, -w * 0.008),
      w * 0.009,
      shinePaint,
    );
    canvas.drawCircle(
      rightEye.translate(-w * 0.008, -w * 0.008),
      w * 0.009,
      shinePaint,
    );
  }

  @override
  bool shouldRepaint(covariant ChuchiFallbackPainter oldDelegate) {
    return oldDelegate.mood != mood;
  }
}
