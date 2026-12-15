import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/design/app_theme.dart';

/// A position hint, not a representation of the detected brand or antenna.
class ReaderIllustration extends StatelessWidget {
  const ReaderIllustration({super.key, this.scanPosition});

  /// Null for the static home illustration. During a scan, 0 is away from
  /// the phone and 1 is the position to hold.
  final double? scanPosition;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).height < 650 ||
        MediaQuery.textScalerOf(context).scale(14) > 19;
    final home = scanPosition == null;
    final lightScan = !home && !AppColors.isDark(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Center(
          child: SizedBox(
            width: compact ? (home ? 164 : 194) : (home ? 210 : 292),
            child: AspectRatio(
              aspectRatio: home ? 250 / 174 : 310 / 178,
              child: CustomPaint(painter: _TapPainter(scanPosition, lightScan)),
            ),
          ),
        ),
      ),
    );
  }
}

class _TapPainter extends CustomPainter {
  const _TapPainter(this.scanPosition, this.lightScan);
  final double? scanPosition;
  final bool lightScan;

  @override
  void paint(Canvas canvas, Size size) {
    final scanning = scanPosition != null;
    canvas.scale(size.width / (scanning ? 310 : 250));
    if (scanning) canvas.translate(20, 2);
    void rotate(double x, double y, double degrees) {
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(degrees * math.pi / 180);
      canvas.translate(-x, -y);
    }

    rotate(96, 85, -10);
    final phone = RRect.fromRectAndRadius(
      const Rect.fromLTWH(62, 12, 80, 149),
      const Radius.circular(16),
    );
    canvas.drawRRect(phone, Paint()..color = const Color(0xffc8dcff));
    canvas.drawRRect(
      phone,
      Paint()
        ..color = lightScan ? const Color(0xff5272ad) : const Color(0xffa6c7ff)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawRRect(
      phone.deflate(3),
      Paint()..color = const Color(0xfff7faff),
    );
    for (final y in [31.0, 48.0]) {
      canvas.drawCircle(
        Offset(80, y),
        7,
        Paint()..color = const Color(0xff345384),
      );
    }
    canvas.restore();

    // Only the card moves. At contact it matches the static home pose.
    canvas.save();
    final distance = 1 - (scanPosition ?? 1.0);
    canvas.translate(61 * distance, 16 * distance);
    rotate(151, 100, 10);
    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(93, 60, 123, 76),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      card.shift(const Offset(0, 5)),
      Paint()..color = const Color(0x380c2865),
    );
    canvas.drawRRect(card, Paint()..color = const Color(0xff72e6cb));
    final stroke = Paint()
      ..color = const Color(0xff209e91)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(109, 112), const Offset(157, 112), stroke);
    canvas.drawLine(const Offset(109, 122), const Offset(133, 122), stroke);
    final label = TextPainter(
      text: const TextSpan(
        text: 'IC',
        style: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: Color(0xff123b66),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, const Offset(107, 68));
    label.dispose();
    canvas.restore();

    canvas.restore();
    stroke.color = lightScan ? AppColors.skyDark : Colors.white;
    canvas.drawPath(
      Path()
        ..moveTo(150, 27)
        ..quadraticBezierTo(170, 12, 190, 27)
        ..moveTo(157, 36)
        ..quadraticBezierTo(170, 26, 183, 36)
        ..moveTo(164, 45)
        ..quadraticBezierTo(170, 40, 176, 45),
      stroke,
    );
  }

  @override
  bool shouldRepaint(_TapPainter oldDelegate) =>
      scanPosition != oldDelegate.scanPosition ||
      lightScan != oldDelegate.lightScan;
}
