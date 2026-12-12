import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/mita_timetable.dart';

/// Native-only, lazy and memory-only. There is deliberately no plaintext fallback.
class ProtectedTimetableRepository {
  static const channel = MethodChannel('app.iccardreader/protected_timetable');
  Future<MitaTimetable>? _cached;

  Future<MitaTimetable> load() => _cached ??= _load();

  Future<MitaTimetable> _load() async {
    try {
      final raw = await channel.invokeMethod<String>('hanzomon');
      if (raw == null) {
        throw const FormatException('Missing protected timetable');
      }
      final timetable = await compute(MitaTimetable.fromJson, raw);
      if (timetable.route != 'TokyoMetro.Hanzomon') {
        throw const FormatException('Unexpected protected route');
      }
      return timetable;
    } catch (_) {
      _cached = null;
      rethrow;
    }
  }
}

/// Fixed Rinkai-only native entry; no plaintext fallback or initial eager load.
class ProtectedRinkaiTimetableRepository {
  Future<MitaTimetable>? _cached;
  Future<MitaTimetable> load() => _cached ??= _load();

  Future<MitaTimetable> _load() async {
    try {
      final raw = await ProtectedTimetableRepository.channel
          .invokeMethod<String>('rinkai');
      if (raw == null) {
        throw const FormatException('Missing protected timetable');
      }
      final timetable = await compute(MitaTimetable.fromJson, raw);
      if (timetable.route != 'TWR.Rinkai') {
        throw const FormatException('Unexpected protected route');
      }
      return timetable;
    } catch (_) {
      _cached = null;
      rethrow;
    }
  }
}

/// Separately authenticated, parsed and cached per line; no all-line preloading.
class ProtectedMetroTimetablesRepository {
  static const routes = {
    'TokyoMetro.Ginza',
    'TokyoMetro.Marunouchi',
    'TokyoMetro.Hibiya',
    'TokyoMetro.Tozai',
    'TokyoMetro.Chiyoda',
    'TokyoMetro.Yurakucho',
    'TokyoMetro.Namboku',
    'TokyoMetro.Fukutoshin',
  };
  final _cached = <String, Future<MitaTimetable>>{};
  Future<List<MitaTimetable>>? _all;

  Future<MitaTimetable> loadRoute(String route) {
    if (!routes.contains(route)) {
      return Future.error(ArgumentError.value(route, 'route'));
    }
    return _cached[route] ??= _load(route);
  }

  Future<List<MitaTimetable>> load() => _all ??= _loadAll();
  Future<List<MitaTimetable>> _loadAll() async {
    try {
      return await Future.wait(routes.map(loadRoute));
    } catch (_) {
      _all = null;
      rethrow;
    }
  }

  Future<MitaTimetable> _load(String route) async {
    try {
      final raw = await ProtectedTimetableRepository.channel
          .invokeMethod<String>('metro_${route.split('.').last.toLowerCase()}');
      if (raw == null) {
        throw const FormatException('Missing Metro data');
      }
      final timetable = await compute(MitaTimetable.fromJson, raw);
      if (timetable.route != route) {
        throw const FormatException('Unexpected protected Metro route');
      }
      return timetable;
    } catch (_) {
      _cached.remove(route);
      rethrow;
    }
  }
}
