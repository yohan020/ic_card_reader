import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';

export 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart'
    show StampLine, StampStation, yamanoteStampLine, yamanoteStampStations;

part 'station_stamp_catalog.g.dart';
part 'stamp_guidance_names.dart';
part 'stamp_passenger_lines.dart';
part 'stamp_station_order.dart';
part 'stamp_station_order.g.dart';

/// Offline research archive. App code must not import this library.
final rawStampLines = List<StampLine>.unmodifiable([
  yamanoteStampLine,
  ...expandedStampLines,
]);
final stampLines = List<StampLine>.unmodifiable(
  _buildPassengerStampLines(rawStampLines).map(_withStationOrder),
);

const archivedStampCodeStations = _expandedCodeStations;
