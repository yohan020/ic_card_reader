import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Decorative preview for a labelled theme option.
class ThemeLandscape extends StatelessWidget {
  const ThemeLandscape({super.key, required this.mode});

  final ThemeMode mode;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: _LandscapePainter.viewBox,
      painter: _LandscapePainter(mode),
    );
  }
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter(this.mode);

  static const viewBox = Size(108, 72);
  final ThemeMode mode;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    // Center-crop the same scene in all three previews.
    final scale = math.max(
      size.width / viewBox.width,
      size.height / viewBox.height,
    );
    canvas
      ..save()
      ..clipRect(Offset.zero & size, doAntiAlias: false)
      ..translate(
        (size.width - viewBox.width * scale) / 2,
        (size.height - viewBox.height * scale) / 2,
      )
      ..scale(scale);
    if (mode != ThemeMode.dark) {
      _scene(canvas, night: false);
    }
    if (mode == ThemeMode.system) {
      canvas.clipRect(const Rect.fromLTRB(54, 0, 108, 72), doAntiAlias: false);
    }
    if (mode != ThemeMode.light) {
      _scene(canvas, night: true);
    }
    canvas.restore();
  }

  static void _scene(Canvas canvas, {required bool night}) {
    final fill = Paint();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    void layer(Path shape, int day, int dark) {
      canvas.drawPath(shape, fill..color = Color(night ? dark : day));
    }

    canvas.drawRect(
      Offset.zero & viewBox,
      fill..color = night ? const Color(0xFF0D2359) : const Color(0xFF87D8FF),
    );
    layer(
      Path()
        ..moveTo(0, 29)
        ..quadraticBezierTo(30, 22, 49, 23)
        ..quadraticBezierTo(68, 24, 108, 16)
        ..lineTo(108, 41)
        ..lineTo(0, 41)
        ..close(),
      0x73D1F7FF,
      0x733659BE,
    );
    if (night) {
      _moonAndStars(canvas, fill);
    } else {
      _sunAndClouds(canvas, fill);
    }

    // Mountain, snowcap, and three layers of foothills.
    layer(
      Path()
        ..moveTo(0, 42)
        ..lineTo(17, 35)
        ..lineTo(39, 15)
        ..quadraticBezierTo(42, 13, 45, 15)
        ..lineTo(75, 41)
        ..close(),
      0xFF7CAAFA,
      0xFF5F86D2,
    );
    layer(
      Path()
        ..moveTo(27, 26)
        ..lineTo(39, 15)
        ..quadraticBezierTo(42, 13, 45, 15)
        ..lineTo(57, 26)
        ..lineTo(49, 24)
        ..lineTo(47, 28)
        ..lineTo(41, 24)
        ..lineTo(35, 27)
        ..lineTo(34, 24)
        ..close(),
      0xFFFFFFFF,
      0xFF9EBDFF,
    );
    layer(
      Path()
        ..moveTo(0, 28)
        ..quadraticBezierTo(16, 31, 31, 39)
        ..quadraticBezierTo(54, 29, 77, 35)
        ..lineTo(108, 26)
        ..lineTo(108, 50)
        ..lineTo(0, 50)
        ..close(),
      0xFF51BABB,
      0xFF3260A1,
    );
    layer(
      Path()
        ..moveTo(0, 35)
        ..quadraticBezierTo(21, 40, 31, 41)
        ..quadraticBezierTo(77, 30, 108, 38)
        ..lineTo(108, 70)
        ..lineTo(0, 70)
        ..close(),
      0xFF24999F,
      0xFF144576,
    );
    layer(
      Path()
        ..moveTo(0, 43)
        ..quadraticBezierTo(30, 39, 51, 47)
        ..quadraticBezierTo(72, 55, 108, 42)
        ..lineTo(108, 72)
        ..lineTo(0, 72)
        ..close(),
      0xFF16707C,
      0xFF0D2E55,
    );

    canvas.drawLine(
      const Offset(0, 51),
      const Offset(108, 51),
      line
        ..color = const Color(0xFF172E5B)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      const Offset(0, 54),
      const Offset(108, 54),
      line
        ..color = const Color(0xFF829EBE)
        ..strokeWidth = 1,
    );
    line
      ..color = night ? const Color(0xFF204787) : const Color(0xFF3055AD)
      ..strokeWidth = 3;
    for (final (x, y) in const <(double, double)>[
      (5, 66),
      (28, 62),
      (53, 62),
      (79, 62),
      (100, 64),
    ]) {
      canvas.drawLine(Offset(x, 54), Offset(x, y), line);
    }
    layer(
      Path()
        ..moveTo(0, 58)
        ..quadraticBezierTo(24, 67, 51, 60)
        ..quadraticBezierTo(78, 53, 108, 61)
        ..lineTo(108, 73)
        ..lineTo(0, 73)
        ..close(),
      0xFF46C491,
      0xFF07555D,
    );
    layer(
      Path()
        ..moveTo(0, 63)
        ..quadraticBezierTo(32, 62, 55, 67)
        ..quadraticBezierTo(78, 72, 108, 62)
        ..lineTo(108, 73)
        ..lineTo(0, 73)
        ..close(),
      0xFF169B83,
      0xFF12375C,
    );
    _train(canvas, fill, line, night: night);
  }

  static void _sunAndClouds(Canvas canvas, Paint fill) {
    canvas.drawCircle(
      const Offset(81, 17),
      9,
      fill..color = const Color(0xFFFFDA64),
    );
    canvas.drawPath(
      Path()
        ..moveTo(4, 19)
        ..quadraticBezierTo(5, 15, 11, 15)
        ..quadraticBezierTo(14, 9, 20, 11)
        ..quadraticBezierTo(24, 11, 25, 15)
        ..quadraticBezierTo(30, 15, 31, 19)
        ..close()
        ..moveTo(65, 25)
        ..quadraticBezierTo(66, 22, 71, 22)
        ..quadraticBezierTo(74, 16, 80, 22)
        ..quadraticBezierTo(86, 22, 87, 25)
        ..close(),
      fill..color = const Color(0xEBFFFFFF),
    );
  }

  static void _moonAndStars(Canvas canvas, Paint fill) {
    canvas.drawPath(
      Path()
        ..moveTo(76, 7)
        ..arcToPoint(
          const Offset(88, 19),
          radius: const Radius.circular(9.2),
          largeArc: true,
          clockwise: false,
        )
        ..arcToPoint(const Offset(76, 7), radius: const Radius.circular(10))
        ..close(),
      fill..color = const Color(0xFFFFE190),
    );
    fill.color = const Color(0xFFE2FAFF);
    void star(double x, double y, double r) {
      canvas.drawPath(
        Path()
          ..moveTo(x, y - r)
          ..lineTo(x + 1, y - 1)
          ..lineTo(x + r, y)
          ..lineTo(x + 1, y + 1)
          ..lineTo(x, y + r)
          ..lineTo(x - 1, y + 1)
          ..lineTo(x - r, y)
          ..lineTo(x - 1, y - 1)
          ..close(),
        fill,
      );
    }

    star(21, 11, 4);
    star(93, 24, 3);
    fill.color = const Color(0xFFD4F3FF);
    canvas
      ..drawCircle(const Offset(44, 6), 1, fill)
      ..drawCircle(const Offset(60, 16), 1, fill)
      ..drawCircle(const Offset(12, 23), 1, fill)
      ..drawCircle(const Offset(96, 8), 1.2, fill);
  }

  static void _train(
    Canvas canvas,
    Paint fill,
    Paint line, {
    required bool night,
  }) {
    const outline = Color(0xFF192F61);
    line
      ..color = outline
      ..strokeWidth = 1;
    final cars = Path()
      ..addRect(const Rect.fromLTWH(-4, 36, 43, 14))
      ..moveTo(40, 36)
      ..lineTo(76, 36)
      ..quadraticBezierTo(83, 36, 86, 43)
      ..lineTo(87, 47)
      ..quadraticBezierTo(87, 50, 83, 50)
      ..lineTo(40, 50)
      ..close();
    canvas.drawPath(cars, fill..color = const Color(0xFFF3FBFF));
    canvas.drawPath(cars, line);
    final cab = Path()
      ..moveTo(74, 38)
      ..lineTo(80, 38)
      ..lineTo(85, 44)
      ..lineTo(74, 44)
      ..close();
    canvas.drawPath(cab, fill..color = const Color(0xFF112B5E));
    canvas.drawPath(cab, line);
    line
      ..color = night ? const Color(0xFF48D7BF) : const Color(0xFF066DE9)
      ..strokeWidth = 2;
    canvas
      ..drawLine(const Offset(-2, 47), const Offset(38, 47), line)
      ..drawLine(const Offset(41, 47), const Offset(85, 47), line);
    line.color = outline;
    canvas
      ..drawLine(const Offset(14, 35), const Offset(26, 35), line)
      ..drawLine(const Offset(50, 35), const Offset(60, 35), line);
    fill.color = night ? const Color(0xFFFFDF87) : const Color(0xFF2B568D);
    for (final x in const <double>[1, 10, 19, 28, 44, 54, 64]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 39, 6, 5),
          const Radius.circular(.8),
        ),
        fill,
      );
    }
    canvas.drawCircle(
      const Offset(83, 46.5),
      1.5,
      fill..color = const Color(0xFFFFF49F),
    );
  }

  @override
  bool shouldRepaint(_LandscapePainter oldDelegate) => oldDelegate.mode != mode;
}
