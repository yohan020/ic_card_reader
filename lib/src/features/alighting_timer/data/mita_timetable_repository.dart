import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../domain/mita_timetable.dart';

/// Loads and parses only on first use; it is not part of app startup.
class MitaTimetableRepository {
  MitaTimetableRepository({AssetBundle? bundle, this.path = assetPath})
    : _bundle = bundle ?? rootBundle;

  static const assetPath = 'assets/data/alighting_timer/toei_mita.json';
  static const shinjukuAssetPath =
      'assets/data/alighting_timer/toei_shinjuku.json';
  static const asakusaAssetPath =
      'assets/data/alighting_timer/toei_asakusa.json';
  static const oedoAssetPath = 'assets/data/alighting_timer/toei_oedo.json';
  static const fukuokaAirportAssetPath =
      'assets/data/alighting_timer/fukuoka_airport.json';
  static const fukuokaHakozakiAssetPath =
      'assets/data/alighting_timer/fukuoka_hakozaki.json';
  static const fukuokaNanakumaAssetPath =
      'assets/data/alighting_timer/fukuoka_nanakuma.json';
  final String path;
  static const nagoyaHigashiyamaAssetPath =
      'assets/data/alighting_timer/nagoya_higashiyama.json';
  final AssetBundle _bundle;
  Future<MitaTimetable>? _cached;

  Future<MitaTimetable> load() => _cached ??= _load();

  Future<MitaTimetable> _load() async {
    try {
      final json = await _bundle.loadString(path);
      return await compute(MitaTimetable.fromJson, json);
    } catch (_) {
      _cached = null;
      rethrow;
    }
  }
}
