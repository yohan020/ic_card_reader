part of 'tools_page.dart';

enum _ToolArt {
  alert,
  passes,
  contactless,
  lockers,
  map;

  Color surface(BuildContext context) {
    final dark = AppColors.isDark(context);
    return switch (this) {
      alert => AppColors.hero(context),
      passes => dark ? const Color(0xff1e3150) : const Color(0xffedf3ff),
      contactless => dark ? const Color(0xff173737) : const Color(0xffe9f7f4),
      lockers => dark ? const Color(0xff3a3022) : const Color(0xfffff3df),
      map => dark ? const Color(0xff302c49) : const Color(0xfff1efff),
    };
  }
}

/// Draws the four 64-unit symbols and the 145 × 118 train illustration.
class _ToolPainter extends CustomPainter {
  const _ToolPainter(this.art);

  final _ToolArt art;

  static const _ink = Color(0xff17387e);
  static const _blue = Color(0xff366bf2);
  static const _mint = Color(0xff89edcf);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    final scale = size.width / (art == _ToolArt.alert ? 145 : 64);
    canvas.scale(scale);
    switch (art) {
      case _ToolArt.alert:
        _train(canvas);
      case _ToolArt.passes:
        _ticket(canvas, -0.30, _blue);
        _ticket(canvas, 0.14, _mint, front: true);
      case _ToolArt.contactless:
        _card(canvas);
      case _ToolArt.lockers:
        _locker(canvas);
      case _ToolArt.map:
        _map(canvas);
    }
    canvas.restore();
  }

  Paint _line([Color color = _ink, double width = 2.4]) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  void _shape(Canvas canvas, Path path, Color color) {
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(path, _line());
  }

  void _ticket(Canvas canvas, double angle, Color color, {bool front = false}) {
    canvas.save();
    canvas.translate(32, front ? 36 : 26);
    canvas.rotate(angle);
    _shape(
      canvas,
      Path()
        ..moveTo(-23, -14)
        ..lineTo(23, -14)
        ..lineTo(23, -4)
        ..cubicTo(17, -4, 17, 4, 23, 4)
        ..lineTo(23, 14)
        ..lineTo(-23, 14)
        ..lineTo(-23, 4)
        ..cubicTo(-17, 4, -17, -4, -23, -4)
        ..close(),
      color,
    );
    if (front) {
      for (double y = -13; y < 14; y += 6) {
        canvas.drawLine(Offset(9, y), Offset(9, y + 2), _line());
      }
      canvas.drawLine(
        const Offset(-14, -3),
        const Offset(0, -3),
        _line(_ink, 3),
      );
      canvas.drawLine(
        const Offset(-14, 4),
        const Offset(-7, 4),
        _line(_ink, 3),
      );
    }
    canvas.restore();
  }

  void _card(Canvas canvas) {
    canvas.save();
    canvas.translate(32, 32);
    canvas.rotate(-.175);
    _shape(
      canvas,
      Path()
        ..addRRect(RRect.fromLTRBR(-25, -14, 22, 18, const Radius.circular(5))),
      _blue,
    );
    canvas.drawRect(const Rect.fromLTWH(-25, -7, 47, 5), Paint()..color = _ink);
    canvas.drawLine(
      const Offset(-18, 10),
      const Offset(-8, 10),
      _line(Colors.white, 3),
    );
    canvas.restore();
    _shape(canvas, Path()..addOval(const Rect.fromLTWH(31, 10, 28, 28)), _mint);
    for (double i = 0; i < 3; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(40 + 4 * i, 21 - 2 * i)
          ..relativeQuadraticBezierTo(2 + i, 3 + 2 * i, 0, 6 + 4 * i),
        _line(),
      );
    }
  }

  void _locker(Canvas canvas) {
    _shape(
      canvas,
      Path()
        ..addRRect(RRect.fromLTRBR(11, 6, 53, 55, const Radius.circular(3))),
      _blue,
    );
    canvas.drawLine(const Offset(32, 7), const Offset(32, 54), _line());
    canvas.drawLine(const Offset(12, 30), const Offset(52, 30), _line());
    for (final p in const [Offset(18, 13), Offset(39, 13), Offset(18, 37)]) {
      canvas.drawLine(p, p.translate(7, 0), _line(Colors.white));
      canvas.drawLine(p.translate(-2, 9), p.translate(-2, 11), _line());
    }
    _shape(
      canvas,
      Path()
        ..addRRect(RRect.fromLTRBR(33, 35, 57, 54, const Radius.circular(4))),
      _mint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(40, 35)
        ..lineTo(40, 32)
        ..cubicTo(40, 25, 50, 25, 50, 32)
        ..lineTo(50, 35)
        ..moveTo(39, 40)
        ..lineTo(39, 49)
        ..moveTo(51, 40)
        ..lineTo(51, 49),
      _line(),
    );
  }

  void _map(Canvas canvas) {
    _shape(
      canvas,
      Path()..addPolygon(const [
        Offset(5, 17),
        Offset(22, 11),
        Offset(41, 17),
        Offset(58, 11),
        Offset(58, 47),
        Offset(41, 53),
        Offset(22, 47),
        Offset(5, 53),
      ], true),
      const Color(0xffe0e9ff),
    );
    _shape(
      canvas,
      Path()..addPolygon(const [
        Offset(22, 11),
        Offset(41, 17),
        Offset(41, 53),
        Offset(22, 47),
      ], true),
      _mint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(11, 40)
        ..lineTo(14, 37)
        ..moveTo(17, 35)
        ..lineTo(20, 33)
        ..moveTo(24, 33)
        ..lineTo(27, 35)
        ..moveTo(31, 37)
        ..lineTo(34, 38)
        ..moveTo(38, 40)
        ..lineTo(41, 38)
        ..moveTo(45, 35)
        ..lineTo(48, 33),
      _line(),
    );
    _shape(
      canvas,
      Path()
        ..moveTo(48, 15)
        ..cubicTo(48, 24, 36, 35, 36, 35)
        ..cubicTo(36, 35, 24, 24, 24, 15)
        ..arcToPoint(const Offset(48, 15), radius: const Radius.circular(12)),
      _blue,
    );
    _shape(
      canvas,
      Path()..addOval(const Rect.fromLTWH(32, 11, 8, 8)),
      Colors.white,
    );
  }

  void _train(Canvas canvas) {
    final lines = Path()
      ..moveTo(0, 76)
      ..lineTo(22, 76)
      ..lineTo(34, 64)
      ..lineTo(145, 64)
      ..moveTo(0, 92)
      ..lineTo(47, 92)
      ..lineTo(60, 79)
      ..lineTo(145, 79)
      ..moveTo(0, 108)
      ..lineTo(32, 108)
      ..lineTo(47, 93)
      ..lineTo(145, 93);
    canvas.drawPath(lines, _line(const Color(0xff6298ff), 2));
    canvas.drawPath(
      Path()
        ..addPolygon(const [
          Offset(32, 114),
          Offset(57, 88),
          Offset(72, 88),
          Offset(57, 114),
        ], true)
        ..addPolygon(const [
          Offset(100, 88),
          Offset(115, 88),
          Offset(140, 114),
          Offset(116, 114),
        ], true),
      Paint()..color = const Color(0xff82e5d1),
    );

    canvas.drawRRect(
      RRect.fromLTRBR(47, 9, 123, 94, const Radius.circular(20)),
      Paint()..color = const Color(0xfff4fbff),
    );
    canvas.drawRRect(
      RRect.fromLTRBR(53, 16, 117, 63, const Radius.circular(13)),
      Paint()..color = const Color(0xff142967),
    );
    canvas.drawLine(
      const Offset(85, 31),
      const Offset(85, 61),
      _line(Colors.white, 3),
    );
    canvas.drawLine(
      const Offset(52, 29),
      const Offset(120, 29),
      _line(Colors.white, 3),
    );
    final shine = _line(const Color(0xff4e6cb0), 5);
    canvas.drawLine(const Offset(61, 53), const Offset(76, 38), shine);
    canvas.drawLine(const Offset(92, 51), const Offset(105, 38), shine);
    canvas.drawRRect(
      RRect.fromLTRBR(74, 20, 96, 25, const Radius.circular(2)),
      Paint()..color = const Color(0xffffcd5b),
    );
    canvas.drawRect(
      const Rect.fromLTWH(47, 66, 76, 6),
      Paint()..color = const Color(0xff29ccb4),
    );
    canvas.drawCircle(const Offset(61, 82), 5, Paint()..color = _ink);
    canvas.drawCircle(const Offset(109, 82), 5, Paint()..color = _ink);

    canvas.translate(30, 59);
    canvas.rotate(-.24);
    canvas.drawCircle(
      Offset.zero,
      27,
      Paint()..color = const Color(0xffffdb78),
    );
    canvas.drawCircle(const Offset(0, 11), 4, Paint()..color = _ink);
    canvas.drawPath(
      Path()
        ..moveTo(-14, 8)
        ..quadraticBezierTo(-10, 2, -10, -5)
        ..arcToPoint(const Offset(10, -5), radius: const Radius.circular(10))
        ..quadraticBezierTo(10, 3, 14, 8)
        ..close(),
      Paint()..color = _ink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-17, -5)
        ..quadraticBezierTo(-17, -11, -13, -15)
        ..moveTo(17, -5)
        ..quadraticBezierTo(17, -11, 13, -15),
      _line(),
    );
  }

  @override
  bool shouldRepaint(_ToolPainter oldDelegate) => art != oldDelegate.art;
}
