import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/core/localization/app_strings.dart';
import 'package:ic_card_reader/src/core/widgets/settings_delete_dialog.dart';

void main() {
  for (final stamps in [false, true]) {
    final target = stamps ? 'station stamps' : 'current history';
    final cancel = find.byKey(
      ValueKey(stamps ? 'stamps-cancel-delete' : 'cancel-clear-history'),
    );
    final confirm = find.byKey(
      ValueKey(stamps ? 'stamps-confirm-delete' : 'confirm-clear-history'),
    );

    testWidgets('$target requires explicit confirmation', (tester) async {
      await _pumpApp(tester);
      for (final action in ['cancel', 'close', 'back', 'outside']) {
        final context = tester.element(find.byType(Scaffold));
        final close = find.byTooltip(strings(context).close);
        final result = showSettingsDeleteDialog(context, stamps: stamps);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsOneWidget);
        expect(find.byType(BottomSheet), findsNothing);
        switch (action) {
          case 'cancel':
            await tester.tap(cancel);
          case 'close':
            await tester.tap(close);
          case 'back':
            await tester.binding.handlePopRoute();
          case 'outside':
            await tester.tapAt(const Offset(2, 2));
        }
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing, reason: action);
        expect(
          await result,
          action == 'back' || action == 'outside' ? isNull : isFalse,
          reason: action,
        );
      }
    });

    for (final (language, size, scale, dark) in const [
      ('ko', Size(320, 568), 1.0, false),
      ('ja', Size(667, 375), 1.0, true),
      ('ja', Size(320, 568), 2.0, true),
      ('en', Size(667, 375), 2.0, false),
    ]) {
      testWidgets('$target dialog $language $size scale=$scale', (
        tester,
      ) async {
        await _pumpApp(
          tester,
          size: size,
          language: language,
          scale: scale,
          dark: dark,
        );
        final result = showSettingsDeleteDialog(
          tester.element(find.byType(Scaffold)),
          stamps: stamps,
        );
        await tester.pumpAndSettle();
        final surface = find
            .descendant(
              of: find.byType(Dialog),
              matching: find.byType(Material),
            )
            .first;
        expect(
          (tester.getCenter(surface) - size.center(Offset.zero)).distance,
          lessThan(.1),
        );
        for (final control in [cancel, confirm, find.byType(IconButton)]) {
          expect(
            tester.getSize(control).shortestSide,
            greaterThanOrEqualTo(48),
          );
        }
        if (scale == 1) {
          expect(
            tester.getRect(cancel).right,
            lessThan(tester.getRect(confirm).left),
          );
          expect(tester.getCenter(cancel).dy, tester.getCenter(confirm).dy);
        } else {
          expect(
            tester.getBottomLeft(cancel).dy,
            lessThan(tester.getTopLeft(confirm).dy),
          );
          expect(tester.getCenter(cancel).dx, tester.getCenter(confirm).dx);
        }

        final notice = find.text(switch (language) {
          'ja' => stamps ? '削除したスタンプは復元できません。' : 'カード内のデータは変わりません。',
          'en' =>
            stamps
                ? 'Deleted stamps can’t be restored.'
                : 'Your physical card stays unchanged.',
          _ => stamps ? '삭제한 스탬프는 복구할 수 없어요.' : '실물 카드의 데이터는 그대로예요.',
        });
        await tester.ensureVisible(notice);
        await tester.pumpAndSettle();
        expect(notice.hitTestable(), findsOneWidget);
        expect(cancel.hitTestable(), findsOneWidget);
        expect(confirm.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(find.byType(Dialog), findsNothing);
        expect(await result, isTrue);
      });
    }
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  Size size = const Size(390, 844),
  String language = 'ko',
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark : AppTheme.light,
      locale: Locale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: scale > 1,
        ),
        child: child!,
      ),
      home: const Scaffold(),
    ),
  );
  await tester.pumpAndSettle();
}
