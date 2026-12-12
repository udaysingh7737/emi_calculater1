import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

const _coinTop = Color(0xFFF6C443);
const _coinSide = Color(0xFFD99A1E);
const _coinEdge = Color(0xFFE8AE2E);

/// Draws [count] gold coins stacked upwards from [bottomCenter].
void paintCoinStack(
  Canvas canvas, {
  required Offset bottomCenter,
  required double coinWidth,
  required int count,
}) {
  final faceHeight = coinWidth * 0.36;
  final thickness = coinWidth * 0.22;
  var bottom = bottomCenter.dy;

  for (var i = 0; i < count; i++) {
    final top = bottom - thickness;
    final face = Rect.fromCenter(
      center: Offset(bottomCenter.dx, top),
      width: coinWidth,
      height: faceHeight,
    );
    final base = face.shift(Offset(0, thickness));
    final side = Path()
      ..addRect(
        Rect.fromLTRB(face.left, face.center.dy, face.right, base.center.dy),
      )
      ..addOval(base);
    canvas.drawPath(side, Paint()..color = _coinSide);
    canvas.drawOval(face, Paint()..color = _coinTop);
    canvas.drawOval(
      face.deflate(coinWidth * 0.12),
      Paint()
        ..color = _coinEdge
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.8, coinWidth * 0.05),
    );
    bottom = top;
  }
}

/// A small house with two stacks of coins, drawn to fit any size.
class HouseIllustrationPainter extends CustomPainter {
  const HouseIllustrationPainter();

  static const _wall = Color(0xFFF7F4EC);
  static const _wallShade = Color(0xFFE6E0D2);
  static const _roof = Color(0xFF2A9D78);
  static const _roofDark = Color(0xFF1C7A5D);
  static const _window = Color(0xFFF9D65C);
  static const _windowFrame = Color(0xFFDDB23C);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Rect box(double l, double t, double r, double b) =>
        Rect.fromLTRB(l * w, t * h, r * w, b * h);

    // Shadow on the ground.
    canvas.drawOval(
      box(0.02, 0.86, 1.0, 1.0),
      Paint()..color = Colors.black.withValues(alpha: 0.18),
    );

    // Lawn.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        box(0.34, 0.84, 0.99, 0.93),
        Radius.circular(h * 0.04),
      ),
      Paint()..color = _roof,
    );

    // Chimney, then walls.
    canvas.drawRect(box(0.78, 0.16, 0.86, 0.40), Paint()..color = _roofDark);
    canvas.drawRect(box(0.41, 0.46, 0.94, 0.86), Paint()..color = _wall);
    canvas.drawRect(box(0.41, 0.46, 0.94, 0.52), Paint()..color = _wallShade);

    // Roof.
    final roof = Path()
      ..moveTo(0.35 * w, 0.52 * h)
      ..lineTo(0.675 * w, 0.14 * h)
      ..lineTo(1.0 * w, 0.52 * h)
      ..close();
    canvas.drawPath(roof, Paint()..color = _roof);
    canvas.drawPath(
      roof,
      Paint()
        ..color = _roofDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, w * 0.02)
        ..strokeJoin = StrokeJoin.round,
    );

    // Door and windows.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        box(0.61, 0.63, 0.73, 0.86),
        topLeft: Radius.circular(w * 0.02),
        topRight: Radius.circular(w * 0.02),
      ),
      Paint()..color = _roofDark,
    );
    final framePaint = Paint()
      ..color = _windowFrame
      ..strokeWidth = math.max(1, w * 0.012);
    for (final left in [0.46, 0.78]) {
      final window = box(left, 0.60, left + 0.11, 0.73);
      canvas.drawRect(window, Paint()..color = _window);
      canvas.drawLine(window.topCenter, window.bottomCenter, framePaint);
      canvas.drawLine(window.centerLeft, window.centerRight, framePaint);
    }

    // Coins: a tall stack and a short one in front of the house.
    paintCoinStack(
      canvas,
      bottomCenter: Offset(0.17 * w, 0.95 * h),
      coinWidth: 0.2 * w,
      count: 6,
    );
    paintCoinStack(
      canvas,
      bottomCenter: Offset(0.33 * w, 0.95 * h),
      coinWidth: 0.2 * w,
      count: 3,
    );
  }

  @override
  bool shouldRepaint(HouseIllustrationPainter oldDelegate) => false;
}

/// Coin stacks beside a green "%" price tag.
class DiscountTagIllustrationPainter extends CustomPainter {
  const DiscountTagIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft shadow under everything.
    canvas.drawOval(
      Rect.fromLTRB(0.02 * w, 0.86 * h, 0.98 * w, 1.0 * h),
      Paint()..color = AppColors.primary.withValues(alpha: 0.12),
    );

    // The tag, tilted to the right.
    canvas.save();
    canvas.translate(0.68 * w, 0.46 * h);
    canvas.rotate(0.32);
    final tagWidth = 0.36 * w;
    final tagHeight = 0.78 * h;
    final notch = tagWidth * 0.32;
    final tag = Path()
      ..moveTo(-tagWidth / 2 + notch, -tagHeight / 2)
      ..lineTo(tagWidth / 2 - notch, -tagHeight / 2)
      ..lineTo(tagWidth / 2, -tagHeight / 2 + notch)
      ..lineTo(tagWidth / 2, tagHeight / 2)
      ..lineTo(-tagWidth / 2, tagHeight / 2)
      ..lineTo(-tagWidth / 2, -tagHeight / 2 + notch)
      ..close();
    canvas.drawShadow(tag, AppColors.primaryDark, 4, false);
    canvas.drawPath(
      tag,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryLight, AppColors.primaryDark],
            ).createShader(
              Rect.fromCenter(
                center: Offset.zero,
                width: tagWidth,
                height: tagHeight,
              ),
            ),
    );
    canvas.drawCircle(
      Offset(0, -tagHeight / 2 + notch * 0.9),
      tagWidth * 0.08,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    final percent = TextPainter(
      text: TextSpan(
        text: '%',
        style: TextStyle(
          color: Colors.white,
          fontSize: tagWidth * 0.62,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    percent.paint(
      canvas,
      Offset(-percent.width / 2, -percent.height / 2 + tagHeight * 0.1),
    );
    percent.dispose();
    canvas.restore();

    // Coins in front of the tag.
    final coinWidth = 0.26 * w;
    paintCoinStack(
      canvas,
      bottomCenter: Offset(0.34 * w, 0.93 * h),
      coinWidth: coinWidth,
      count: 6,
    );
    paintCoinStack(
      canvas,
      bottomCenter: Offset(0.15 * w, 0.95 * h),
      coinWidth: coinWidth,
      count: 2,
    );
  }

  @override
  bool shouldRepaint(DiscountTagIllustrationPainter oldDelegate) => false;
}

/// A small green car seen from the side.
class CarIllustrationPainter extends CustomPainter {
  const CarIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset at(double x, double y) => Offset(x * w, y * h);

    // Shadow.
    canvas.drawOval(
      Rect.fromLTRB(0.04 * w, 0.82 * h, 0.98 * w, 0.98 * h),
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );

    // Body.
    final body = Path()
      ..moveTo(0.04 * w, 0.74 * h)
      ..lineTo(0.05 * w, 0.52 * h)
      ..quadraticBezierTo(0.08 * w, 0.44 * h, 0.28 * w, 0.42 * h)
      ..lineTo(0.40 * w, 0.20 * h)
      ..quadraticBezierTo(0.42 * w, 0.17 * h, 0.48 * w, 0.17 * h)
      ..lineTo(0.70 * w, 0.17 * h)
      ..quadraticBezierTo(0.74 * w, 0.17 * h, 0.77 * w, 0.22 * h)
      ..lineTo(0.87 * w, 0.40 * h)
      ..quadraticBezierTo(0.97 * w, 0.44 * h, 0.97 * w, 0.54 * h)
      ..lineTo(0.97 * w, 0.74 * h)
      ..close();
    canvas.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF45C996), Color(0xFF1F9A6C)],
        ).createShader(Offset.zero & size),
    );

    // Windows.
    final glass = Paint()..color = const Color(0xFFD3F0F4);
    canvas.drawPath(
      Path()
        ..moveTo(0.33 * w, 0.41 * h)
        ..lineTo(0.43 * w, 0.24 * h)
        ..lineTo(0.56 * w, 0.24 * h)
        ..lineTo(0.56 * w, 0.41 * h)
        ..close(),
      glass,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0.60 * w, 0.41 * h)
        ..lineTo(0.60 * w, 0.24 * h)
        ..lineTo(0.71 * w, 0.24 * h)
        ..lineTo(0.81 * w, 0.41 * h)
        ..close(),
      glass,
    );

    // Lights.
    canvas.drawCircle(
      at(0.08, 0.54),
      0.04 * h + 1,
      Paint()..color = const Color(0xFFF9D65C),
    );
    canvas.drawRect(
      Rect.fromLTRB(0.92 * w, 0.50 * h, 0.97 * w, 0.58 * h),
      Paint()..color = const Color(0xFFE86A5A),
    );

    // Wheels.
    final wheelRadius = 0.2 * h;
    for (final x in [0.25, 0.77]) {
      final center = at(x, 0.74);
      canvas.drawCircle(
        center,
        wheelRadius,
        Paint()..color = const Color(0xFF23313A),
      );
      canvas.drawCircle(
        center,
        wheelRadius * 0.5,
        Paint()..color = const Color(0xFFC9D2D6),
      );
    }
  }

  @override
  bool shouldRepaint(CarIllustrationPainter oldDelegate) => false;
}
