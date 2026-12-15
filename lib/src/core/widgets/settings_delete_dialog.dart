import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../design/app_theme.dart';
import '../localization/app_strings.dart';

/// Leaves the actual deletion to the caller, and only on an explicit true.
Future<bool?> showSettingsDeleteDialog(
  BuildContext context, {
  required bool stamps,
}) {
  const curve = Cubic(.2, .75, .24, 1);
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showDialog<bool>(
    context: context,
    barrierColor: AppColors.isDark(context)
        ? const Color(0xB0030A14)
        : const Color(0x8A0C182F),
    animationStyle: reduceMotion
        ? AnimationStyle.noAnimation
        : const AnimationStyle(
            duration: Duration(milliseconds: 190),
            curve: curve,
          ),
    builder: (context) {
      final dialog = _SettingsDeleteDialog(stamps: stamps);
      final animation = ModalRoute.of(context)?.animation;
      return BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 1.05, sigmaY: 1.05),
        child: reduceMotion || animation == null
            ? dialog
            : AnimatedBuilder(
                animation: animation,
                child: dialog,
                builder: (_, child) {
                  final remaining = 1 - curve.transform(animation.value);
                  return Transform.translate(
                    offset: Offset(0, 7 * remaining),
                    child: Transform.scale(
                      scale: 1 - .015 * remaining,
                      child: child,
                    ),
                  );
                },
              ),
      );
    },
  );
}

class _SettingsDeleteDialog extends StatelessWidget {
  const _SettingsDeleteDialog({required this.stamps});
  final bool stamps;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final narrow = size.width < 356;
    final short = size.height <= 580;
    final actionSize = MediaQuery.textScalerOf(context).scale(15);
    final large = actionSize > 15;
    final inset = narrow
        ? 15.0
        : large
        ? 18.0
        : 22.0;
    final dark = AppColors.isDark(context);
    final title = stamps
        ? localized(
            context,
            '역 스탬프를 모두 삭제할까요?',
            'Delete all station stamps?',
            '駅スタンプをすべて削除しますか？',
          )
        : strings(context).clearHistoryQuestion;
    final description = stamps
        ? localized(
            context,
            '모든 노선의 수집 기록만 삭제해요.\n이용내역과 설정은 그대로예요.',
            'This deletes the stamps collected on every line. Your history and settings stay the same.',
            '全路線の収集記録のみを削除します。利用履歴と設定は残ります。',
          )
        : localized(
            context,
            '이번에 읽은 이용내역과 원본 기록을\n앱 화면에서 지워요.',
            'The app will clear the history and raw records shown for your latest scan.',
            '今回読み取った利用履歴と元の記録をアプリの画面から消去します。',
          );
    final summary = Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            inset,
            short
                ? 10
                : large
                ? 24
                : 26,
            inset,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                size: Size.square(
                  short
                      ? 42
                      : large
                      ? 58
                      : 72,
                ),
                painter: _DeleteSymbol(stamps: stamps, dark: dark),
              ),
              SizedBox(
                height: short
                    ? 8
                    : large
                    ? 12
                    : 16,
              ),
              Semantics(
                header: true,
                namesRoute: true,
                container: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 19,
                    height: 1.35,
                    letterSpacing: -.65,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(height: short ? 7 : 9),
              Text(
                large ? description.replaceAll('\n', ' ') : description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.mutedText(context),
                  fontSize: 14,
                  height: 1.55,
                  letterSpacing: -.28,
                ),
              ),
              SizedBox(height: short ? 10 : 18),
              _DeleteNotice(stamps: stamps, large: large, narrow: narrow),
            ],
          ),
        ),
        PositionedDirectional(
          top: large ? 5 : 6,
          end: large ? 4 : 6,
          child: IconButton(
            tooltip: strings(context).close,
            onPressed: () => Navigator.pop(context, false),
            color: AppColors.mutedText(context),
            icon: const Icon(Icons.close_rounded, size: 20),
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
          ),
        ),
      ],
    );

    return Dialog(
      key: ValueKey(stamps ? 'stamps-delete-dialog' : 'clear-history-dialog'),
      semanticsRole: ui.SemanticsRole.alertDialog,
      insetPadding: EdgeInsets.symmetric(
        horizontal: narrow ? 14 : 20,
        vertical: short ? 10 : 20,
      ),
      constraints: const BoxConstraints(maxWidth: 420),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      clipBehavior: Clip.antiAlias,
      elevation: 12,
      shadowColor: const Color(0x40081324),
      surfaceTintColor: Colors.transparent,
      backgroundColor: dark ? const Color(0xFF1B2735) : Colors.white,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final stacked =
              actionSize >= 30 ||
              (large && usesJapanese(context)) ||
              bounds.maxWidth - 2 * inset < actionSize * 10 + 42;
          final actions = Padding(
            padding: EdgeInsets.fromLTRB(
              inset,
              short
                  ? 10
                  : large
                  ? 16
                  : 21,
              inset,
              short
                  ? 10
                  : large
                  ? 18
                  : 22,
            ),
            child: _DeleteActions(stamps: stamps, stacked: stacked),
          );
          // Keep the controls available while the copy scrolls. When even the
          // controls would occupy most of the viewport, let everything scroll.
          if (bounds.maxHeight < (stacked ? 220 : 145) ||
              actionSize > 30 ||
              bounds.maxWidth < 240) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [summary, actions],
              ),
            );
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(child: SingleChildScrollView(child: summary)),
              actions,
            ],
          );
        },
      ),
    );
  }
}

class _DeleteNotice extends StatelessWidget {
  const _DeleteNotice({
    required this.stamps,
    required this.large,
    required this.narrow,
  });
  final bool stamps;
  final bool large;
  final bool narrow;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final color = stamps
        ? (dark ? const Color(0xFFFFB3B7) : const Color(0xFFB32B37))
        : (dark ? const Color(0xFFB3CEFF) : const Color(0xFF2050BD));
    final message = stamps
        ? localized(
            context,
            '삭제한 스탬프는 복구할 수 없어요.',
            'Deleted stamps can’t be restored.',
            '削除したスタンプは復元できません。',
          )
        : localized(
            context,
            '실물 카드의 데이터는 그대로예요.',
            'Your physical card stays unchanged.',
            'カード内のデータは変わりません。',
          );
    return Container(
      alignment: Alignment.center,
      constraints: const BoxConstraints(minHeight: 48),
      padding: EdgeInsets.all(narrow ? 10 : 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        color: stamps
            ? (dark ? const Color(0xFF422B38) : const Color(0xFFFFF0F0))
            : (dark ? const Color(0xFF233C5D) : const Color(0xFFEDF4FF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: large
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: large ? 4 : 0),
            child: Icon(
              stamps ? Icons.warning_amber_rounded : Icons.credit_card_rounded,
              color: color,
              size: 19,
            ),
          ),
          SizedBox(width: narrow ? 6 : 8),
          Flexible(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                height: 1.45,
                letterSpacing: -.26,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteActions extends StatelessWidget {
  const _DeleteActions({required this.stamps, required this.stacked});
  final bool stamps;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final dark = AppColors.isDark(context);
    final style = FilledButton.styleFrom(
      minimumSize: const Size(48, 50),
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        fontSize: 15,
        height: 1.3,
        fontWeight: FontWeight.w700,
        letterSpacing: -.3,
      ),
    );
    final cancel = FilledButton(
      key: ValueKey(stamps ? 'stamps-cancel-delete' : 'cancel-clear-history'),
      autofocus: true,
      onPressed: () => Navigator.pop(context, false),
      style: style.copyWith(
        foregroundColor: WidgetStatePropertyAll(
          Theme.of(context).colorScheme.onSurface,
        ),
        backgroundColor: WidgetStatePropertyAll(
          dark ? const Color(0xFF2C3B4D) : const Color(0xFFEDF1F7),
        ),
      ),
      child: Text(strings(context).cancel, textAlign: TextAlign.center),
    );
    final confirm = FilledButton(
      key: ValueKey(stamps ? 'stamps-confirm-delete' : 'confirm-clear-history'),
      onPressed: () => Navigator.pop(context, true),
      style: style.copyWith(
        foregroundColor: WidgetStatePropertyAll(
          dark ? const Color(0xFF60121C) : Colors.white,
        ),
        backgroundColor: WidgetStatePropertyAll(
          dark ? const Color(0xFFFF999F) : const Color(0xFFD43140),
        ),
      ),
      child: Text(
        stamps
            ? localized(context, '전체 삭제', 'Delete all', 'すべて削除')
            : localized(context, '지우기', 'Clear', '消去'),
        textAlign: TextAlign.center,
      ),
    );
    return stacked
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [cancel, const SizedBox(height: 8), confirm],
          )
        : Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: 10),
              Expanded(child: confirm),
            ],
          );
  }
}

/// The raised lid and the tilted stamp share the preview's 72-unit canvas.
class _DeleteSymbol extends CustomPainter {
  const _DeleteSymbol({required this.stamps, required this.dark});
  final bool stamps;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final symbol = dark ? const Color(0xFFFF969B) : const Color(0xFFD63C49);
    final shine = dark ? const Color(0xFF332132) : Colors.white;
    final tint = dark ? const Color(0xFF94485B) : const Color(0xFFFFB2B3);
    final fill = Paint()
      ..color = dark ? const Color(0xFF462B3B) : const Color(0xFFFFF0F0);
    final line = Paint()
      ..color = symbol
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    void shape(Path path, Color color) {
      canvas.drawPath(path, fill..color = color);
      canvas.drawPath(path, line);
    }

    canvas.save();
    canvas.scale(size.width / 72);
    canvas.drawCircle(const Offset(36, 36), 36, fill);
    if (stamps) {
      canvas.save();
      canvas.translate(36, 37);
      canvas.rotate(.20944);
      canvas.translate(-36, -37);
      shape(
        Path()
          ..moveTo(30.5, 36)
          ..cubicTo(30.5, 30.7, 27.5, 28, 27.5, 22.6)
          ..arcToPoint(
            const Offset(44.5, 22.6),
            radius: const Radius.circular(8.5),
          )
          ..cubicTo(44.5, 28, 41.5, 30.7, 41.5, 36),
        symbol,
      );
      canvas.drawPath(
        Path()
          ..moveTo(31.7, 22.3)
          ..quadraticBezierTo(32, 18.9, 35.3, 18.5),
        line
          ..color = shine
          ..strokeWidth = 2.5,
      );
      line
        ..color = symbol
        ..strokeWidth = 2.85;
      shape(
        Path()
          ..moveTo(20, 47)
          ..lineTo(20, 43.8)
          ..cubicTo(20, 38.6, 23.1, 35.8, 28.1, 35.8)
          ..lineTo(43.9, 35.8)
          ..cubicTo(48.9, 35.8, 52, 38.6, 52, 43.8)
          ..lineTo(52, 47)
          ..close(),
        shine,
      );
      shape(Path()..addRect(const Rect.fromLTWH(24, 47, 24, 4)), symbol);
      canvas.drawLine(
        const Offset(26, 40),
        const Offset(36, 40),
        line..color = tint,
      );
      canvas.restore();
      canvas.drawLine(
        const Offset(19, 56),
        const Offset(49, 56),
        line
          ..color = symbol
          ..strokeWidth = 3.2,
      );
    } else {
      shape(
        Path()
          ..moveTo(22.5, 28)
          ..lineTo(49.5, 28)
          ..lineTo(47.5, 50.7)
          ..arcToPoint(
            const Offset(43.5, 54.3),
            radius: const Radius.circular(4),
          )
          ..lineTo(28.5, 54.3)
          ..arcToPoint(
            const Offset(24.5, 50.7),
            radius: const Radius.circular(4),
          )
          ..close(),
        shine,
      );
      canvas.drawPath(
        Path()
          ..moveTo(24.1, 29.5)
          ..lineTo(47.9, 29.5)
          ..lineTo(47.6, 33.5)
          ..lineTo(24.4, 33.5)
          ..close(),
        fill..color = tint,
      );
      canvas.drawLine(
        const Offset(32, 36),
        const Offset(32, 47),
        line..strokeWidth = 3,
      );
      canvas.drawLine(const Offset(40, 36), const Offset(40, 47), line);
      canvas.translate(34, 24);
      canvas.rotate(-.17453);
      canvas.translate(-34, -24);
      canvas.drawPath(
        Path()
          ..moveTo(27.5, 22)
          ..lineTo(27.5, 18.3)
          ..quadraticBezierTo(27.5, 15.3, 30.5, 15.3)
          ..lineTo(37.5, 15.3)
          ..quadraticBezierTo(40.5, 15.3, 40.5, 18.3)
          ..lineTo(40.5, 22),
        line..strokeWidth = 2.85,
      );
      shape(
        Path()
          ..moveTo(18, 23)
          ..quadraticBezierTo(18, 20.7, 20.5, 20.7)
          ..lineTo(47.5, 20.7)
          ..quadraticBezierTo(50, 20.7, 50, 23)
          ..lineTo(50, 24.5)
          ..lineTo(18, 24.5)
          ..close(),
        symbol,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DeleteSymbol oldDelegate) =>
      oldDelegate.stamps != stamps || oldDelegate.dark != dark;
}
