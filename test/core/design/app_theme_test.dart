import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/core/design/app_theme.dart';

void main() {
  testWidgets('large blue surfaces stay distinct from interactive accents', (
    tester,
  ) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          home: const Scaffold(),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(Scaffold));
      final surface = AppColors.hero(context);
      expect(surface, dark ? const Color(0xFF163A91) : const Color(0xFF365CB3));
      expect(
        AppColors.accent(context),
        dark ? const Color(0xFFA5C4FF) : const Color(0xFF1F51D6),
      );
      for (final text in [Colors.white, const Color(0xFFEDF4FF)]) {
        final contrast =
            (text.computeLuminance() + .05) /
            (surface.computeLuminance() + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('uses the lightweight ripple for segmented control feedback', () {
    final theme = AppTheme.light;
    final style = theme.segmentedButtonTheme.style;

    expect(theme.splashFactory, InkRipple.splashFactory);
    expect(style?.animationDuration, const Duration(milliseconds: 220));
  });

  test('keeps dark primary buttons readable', () {
    final style = AppTheme.dark.filledButtonTheme.style;

    expect(style?.backgroundColor?.resolve(<WidgetState>{}), AppColors.skyDark);
    expect(style?.foregroundColor?.resolve(<WidgetState>{}), Colors.white);
  });
}
