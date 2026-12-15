part of 'stamp_book_page.dart';

class _BookSummary extends StatelessWidget {
  const _BookSummary(this.session);
  final StationStampSession session;

  @override
  Widget build(BuildContext context) {
    final c = StampBookColors(context);
    Widget metric(String id, String label, int value, int total) => Expanded(
      child: Column(
        key: ValueKey('stamp-summary-$id'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          Wrap(
            spacing: 3,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Text(
                session.ready ? '$value' : '—',
                style: const TextStyle(
                  fontSize: 29,
                  height: 1.2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 3),
                child: Text(
                  '/ $total',
                  style: TextStyle(
                    color: c.teal,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final numbers = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          metric(
            'collected',
            localized(context, '모은 역', 'Collected stations', '集めた駅'),
            stampBookCollectedCount(session),
            stampBookStationIds.length,
          ),
          VerticalDivider(
            key: const ValueKey('stamp-summary-divider'),
            width: 20,
            thickness: 1,
            color: c.teal.withValues(alpha: .3),
          ),
          metric(
            'completed',
            localized(context, '완료 노선', 'Completed lines', '達成した路線'),
            stampBookCompletedCount(session),
            stampBookLines.length,
          ),
        ],
      ),
    );
    final title = Text(
      localized(context, '나의 여행 수첩', 'My travel book', '私の旅手帳'),
      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
    );
    const train = CustomPaint(size: Size(106, 81), painter: _BookTrain());
    return Container(
      decoration: BoxDecoration(
        color: c.dark ? const Color(0xff263d39) : const Color(0xffe1ebe3),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: c.dark ? const Color(0xff39564f) : const Color(0xffd2e0d7),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, box) {
          final compact =
              box.maxWidth < MediaQuery.textScalerOf(context).scale(288);
          if (compact) {
            return Column(
              children: [
                Row(
                  children: [
                    Expanded(child: title),
                    const SizedBox(
                      width: 72,
                      height: 55,
                      child: FittedBox(child: train),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                numbers,
              ],
            );
          }
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [title, const SizedBox(height: 9), numbers],
                ),
              ),
              const SizedBox(width: 8),
              train,
            ],
          );
        },
      ),
    );
  }
}

// Original B illustration in its 132 × 100 coordinate space.
class _BookTrain extends CustomPainter {
  const _BookTrain();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 132, size.height / 100);
    void fill(Path path, int color) =>
        canvas.drawPath(path, Paint()..color = Color(color));
    void stroke(Path path, int color, double width) => canvas.drawPath(
      path,
      Paint()
        ..color = Color(color)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width,
    );
    stroke(
      Path()
        ..moveTo(3, 74)
        ..lineTo(81, 96)
        ..moveTo(21, 68)
        ..lineTo(104, 91),
      0xff91aba0,
      2,
    );
    fill(
      Path()
        ..moveTo(10, 77)
        ..lineTo(83, 97)
        ..lineTo(127, 80)
        ..lineTo(60, 66)
        ..close(),
      0x1a213f42,
    );
    fill(
      Path()
        ..moveTo(14, 63)
        ..lineTo(84, 81)
        ..lineTo(111, 73)
        ..lineTo(110, 82)
        ..lineTo(83, 91)
        ..lineTo(14, 71)
        ..close(),
      0xff375956,
    );
    for (final p in const [
      Offset(24, 71),
      Offset(35, 74),
      Offset(65, 82),
      Offset(76, 85),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: p, width: 9, height: 11),
        Paint()..color = const Color(0xff254747),
      );
    }
    stroke(
      Path()
        ..moveTo(46, 19)
        ..lineTo(37, 11)
        ..lineTo(51, 7)
        ..lineTo(61, 16)
        ..moveTo(34, 10)
        ..lineTo(56, 5),
      0xff50736e,
      2,
    );
    final roof = Path()
      ..moveTo(12, 33)
      ..quadraticBezierTo(12, 26, 19, 24)
      ..lineTo(46, 17)
      ..quadraticBezierTo(51, 16, 57, 18)
      ..lineTo(110, 28)
      ..quadraticBezierTo(118, 30, 118, 37)
      ..lineTo(84, 46)
      ..close();
    fill(roof, 0xfffffdf1);
    stroke(roof, 0xff588078, 1.5);
    final side = Path()
      ..moveTo(12, 33)
      ..quadraticBezierTo(12, 27, 19, 28)
      ..lineTo(80, 39)
      ..quadraticBezierTo(86, 40, 86, 46)
      ..lineTo(86, 84)
      ..lineTo(12, 65)
      ..close();
    fill(side, 0xffbad2ca);
    stroke(side, 0xff50736e, 1.5);
    fill(
      Path()
        ..moveTo(12, 36)
        ..lineTo(86, 50)
        ..lineTo(86, 75)
        ..lineTo(12, 57)
        ..close(),
      0xffedead9,
    );
    fill(
      Path()
        ..moveTo(12, 55)
        ..lineTo(86, 72)
        ..lineTo(86, 78)
        ..lineTo(12, 60)
        ..close(),
      0xff4b8881,
    );
    stroke(
      Path()
        ..moveTo(12, 61)
        ..lineTo(86, 79),
      0xffbc7757,
      2,
    );
    canvas.save();
    canvas.translate(16, 36);
    canvas.skew(0, .215);
    for (final x in const [0.0, 12.0, 24.0, 37.0, 51.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, 0, x == 0 ? 7 : 9, 13),
          const Radius.circular(1),
        ),
        Paint()..color = const Color(0xff39595a),
      );
    }
    for (final x in const [10.0, 22.0, 49.0, 62.0]) {
      stroke(
        Path()
          ..moveTo(x, -3)
          ..lineTo(x, x < 30 ? 29 : 31),
        0xff698984,
        1,
      );
    }
    canvas.restore();
    final front = Path()
      ..moveTo(78, 47)
      ..quadraticBezierTo(78, 39, 86, 37)
      ..lineTo(109, 30)
      ..quadraticBezierTo(120, 27, 121, 39)
      ..lineTo(121, 73)
      ..quadraticBezierTo(121, 78, 116, 80)
      ..lineTo(88, 89)
      ..quadraticBezierTo(78, 91, 78, 81)
      ..close();
    fill(front, 0xfffff9e6);
    stroke(front, 0xff4d706c, 1.6);
    fill(
      Path()
        ..moveTo(81, 48)
        ..quadraticBezierTo(81, 41, 87, 40)
        ..lineTo(110, 33)
        ..quadraticBezierTo(118, 31, 118, 41)
        ..lineTo(118, 59)
        ..lineTo(81, 70)
        ..close(),
      0xff284b4c,
    );
    fill(
      Path()
        ..moveTo(84, 50)
        ..lineTo(115, 41)
        ..lineTo(115, 57)
        ..lineTo(84, 66)
        ..close(),
      0xff719397,
    );
    fill(
      Path()
        ..moveTo(88, 49)
        ..lineTo(98, 46)
        ..lineTo(87, 65)
        ..lineTo(84, 66)
        ..lineTo(84, 57)
        ..close()
        ..moveTo(105, 44)
        ..lineTo(113, 42)
        ..lineTo(102, 61)
        ..lineTo(96, 63)
        ..close(),
      0x99b8d6cf,
    );
    stroke(
      Path()
        ..moveTo(100, 44)
        ..lineTo(100, 62),
      0xff284b4c,
      2.7,
    );
    stroke(
      Path()
        ..moveTo(93, 44)
        ..lineTo(106, 40),
      0xffffcc8b,
      2.6,
    );
    fill(
      Path()
        ..moveTo(79, 72)
        ..lineTo(120, 60)
        ..lineTo(120, 66)
        ..lineTo(79, 79)
        ..close(),
      0xff428076,
    );
    stroke(
      Path()
        ..moveTo(79, 80)
        ..lineTo(120, 67),
      0xffbc7757,
      2,
    );
    fill(
      Path()
        ..moveTo(81, 83)
        ..lineTo(119, 71)
        ..lineTo(119, 77)
        ..lineTo(83, 88)
        ..close(),
      0xff507571,
    );
    for (final p in const [Offset(86, 74), Offset(113, 66)]) {
      canvas.drawCircle(p, 2.6, Paint()..color = const Color(0xffffeabc));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BookTrain oldDelegate) => false;
}
