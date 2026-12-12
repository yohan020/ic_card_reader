import 'package:flutter_test/flutter_test.dart';
import 'package:ic_card_reader/src/features/alighting_timer/domain/alert_station_scope.dart';

void main() {
  test('unions only lines shared directly by the selected departure', () {
    final scope = AlertStationScope({
      'mita': ['sugamo', 'jimbocho', 'otemachi'],
      'hanzomon': ['jimbocho', 'otemachi', 'kudanshita'],
      'shinjuku': ['jimbocho', 'kudanshita', 'shinjuku'],
      'other': ['shinjuku', 'different-station'],
    });
    expect(scope.departures, {
      'sugamo',
      'jimbocho',
      'otemachi',
      'kudanshita',
      'shinjuku',
      'different-station',
    });
    expect(scope.destinationsFrom('sugamo'), {'jimbocho', 'otemachi'});
    expect(scope.destinationsFrom('jimbocho'), {
      'sugamo',
      'otemachi',
      'kudanshita',
      'shinjuku',
    });
    expect(scope.destinationsFrom(null), isEmpty);
  });
}
