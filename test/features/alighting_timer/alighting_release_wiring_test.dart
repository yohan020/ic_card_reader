import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

// Source-level release wiring checks; these do not replace an Android release
// installation/notification test (the agent does not build application bundles).
void main() {
  test('Android tool entry has no debug-only gate', () {
    final source = File(
      'lib/src/features/card_reader/presentation/card_reader_page.dart',
    ).readAsStringSync();
    final callback = source.substring(
      source.indexOf('onOpenAlightingTimer:'),
      source.indexOf('onOpenStationMaps:'),
    );
    expect(
      callback,
      contains('!kIsWeb && defaultTargetPlatform == TargetPlatform.android'),
    );
    expect(callback, isNot(contains('kDebugMode')));
    expect(callback, isNot(contains('kReleaseMode')));
    expect(callback, contains('MitaTimerPage('));
  });

  test(
    'native alert and protected timetable channels register in all builds',
    () {
      final activity = File(
        'android/app/src/main/kotlin/app/iccardreader/ic_card_reader/MainActivity.kt',
      ).readAsStringSync();
      expect(
        activity,
        contains('ProtectedTimetable(applicationContext)::handle'),
      );
      expect(activity, contains('AlightingTimerAlarm(this)::handle'));
      expect(activity, isNot(contains('FLAG_DEBUGGABLE')));
      expect(activity, isNot(contains('BuildConfig.DEBUG')));
    },
  );

  test('alarm permissions and private receiver belong to main manifest', () {
    final main = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final debug = File(
      'android/app/src/debug/AndroidManifest.xml',
    ).readAsStringSync();
    for (final permission in [
      'POST_NOTIFICATIONS',
      'SCHEDULE_EXACT_ALARM',
      'VIBRATE',
    ]) {
      expect('android.permission.$permission'.allMatches(main).length, 1);
      expect(debug, isNot(contains(permission)));
    }
    expect(
      main,
      contains(
        '<receiver android:name=".AlightingTimerReceiver" android:exported="false"',
      ),
    );
    expect(debug, isNot(contains('AlightingTimerReceiver')));
  });
}
