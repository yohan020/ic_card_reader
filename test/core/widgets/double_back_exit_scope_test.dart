import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/l10n/app_localizations.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';
import 'package:ic_card_reader/src/core/widgets/double_back_exit_scope.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late int exits;
  setUp(() {
    exits = 0;
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits++;
        return null;
      },
    );
  });
  tearDown(() {
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    );
  });
  Future<void> show(
    WidgetTester tester, {
    String locale = 'ko',
    bool dark = false,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: dark ? AppTheme.dark : AppTheme.light,
        home: DoubleBackExitScope(
          child: Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => Scaffold(
                          appBar: AppBar(title: const Text('Child')),
                        ),
                      ),
                    ),
                    child: const Text('Open child'),
                  ),
                  TextButton(
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      builder: (_) =>
                          const SizedBox(height: 150, child: Text('Popup')),
                    ),
                    child: const Text('Open popup'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  for (final locale in ['ko', 'en', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('root requires two back presses $locale dark=$dark', (
        tester,
      ) async {
        await show(tester, locale: locale, dark: dark);
        await back(tester);
        expect(exits, 0);
        expect(
          find.text(switch (locale) {
            'en' => 'Press back again to exit.',
            'ja' => 'もう一度戻ると終了します。',
            _ => '뒤로가기를 한 번 더 누르면 종료돼요.',
          }),
          findsOneWidget,
        );
        await back(tester);
        expect(exits, 1);
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets('exit window expires after two seconds', (tester) async {
    await show(tester);
    await back(tester);
    await tester.pump(const Duration(seconds: 3));
    await back(tester);
    expect(exits, 0);
    await back(tester);
    expect(exits, 1);
  });
  for (final target in ['child', 'popup']) {
    testWidgets('$target back is local and clears prior exit intent', (
      tester,
    ) async {
      await show(tester);
      await back(tester);
      await tester.tap(
        find.text(target == 'child' ? 'Open child' : 'Open popup'),
      );
      await tester.pumpAndSettle();
      await back(tester);
      expect(exits, 0);
      expect(find.text(target == 'child' ? 'Child' : 'Popup'), findsNothing);
      await back(tester);
      expect(exits, 0);
      await back(tester);
      expect(exits, 1);
    });
  }
  testWidgets('backgrounding resets exit intent', (tester) async {
    await show(tester);
    await back(tester);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await back(tester);
    expect(exits, 0);
    await back(tester);
    expect(exits, 1);
  });
  testWidgets('disposing cancels pending exit timer', (tester) async {
    await show(tester);
    await back(tester);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
    expect(exits, 0);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'non Android preserves normal root back behavior',
    (tester) async {
      await show(tester);
      await back(tester);
      expect(exits, 1);
      expect(find.byKey(const ValueKey('double-back-exit-hint')), findsNothing);
    },
    variant: TargetPlatformVariant({TargetPlatform.iOS}),
  );
}
