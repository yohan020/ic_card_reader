import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ic_card_reader/src/features/station_stamps/data/stamp_collection_store.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/station_stamp_session.dart';
import 'package:ic_card_reader/src/features/station_stamps/domain/stamp_book_catalog.dart';
import '../../../tool/station_stamp_archive/catalog.dart' show rawStampLines;

class MemoryStampStore implements StampCollectionStore {
  List<String> ids = [];
  bool readFailure = false, writeFailure = false;
  int reads = 0;
  Completer<void>? barrier;
  final writes = <List<String>>[];
  @override
  Future<List<String>> read() async {
    reads++;
    if (barrier != null) await barrier!.future;
    if (readFailure) throw StateError('synthetic read failure');
    return [...ids];
  }

  @override
  Future<void> write(List<String> value) async {
    if (writeFailure) throw StateError('synthetic write failure');
    ids = [...value];
    writes.add([...value]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('home reads a scoped count and full restore reuses that read', () async {
    final store = MemoryStampStore()
      ..ids = ['jr-east:tokyo', 'jr-east:tokyo', 'jr-east:ueno', 'invalid'];
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.loadPreviewCount({'jr-east:tokyo'});
    expect(session.previewCount, 1);
    expect(session.ready, isFalse);
    expect(session.collected, isEmpty);
    await session.restore();
    await session.restore();
    expect(session.collected, {'jr-east:tokyo', 'jr-east:ueno'});
    expect(store.reads, 1);
  });

  test('simultaneous empty preview and restore share one read', () async {
    final store = MemoryStampStore()..barrier = Completer<void>();
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    final preview = session.loadPreviewCount({'jr-east:tokyo'});
    final restore = session.restore();
    expect(session.loading, isTrue);
    expect(session.previewCount, isNull);
    expect(store.reads, 1);
    store.barrier!.complete();
    await Future.wait([preview, restore]);
    expect(session.ready, isTrue);
    expect(session.count, 0);
    expect(store.reads, 1);
  });

  test('failed count is unknown and does not block restore on entry', () async {
    final store = MemoryStampStore()
      ..ids = ['jr-east:tokyo']
      ..readFailure = true;
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.loadPreviewCount({'jr-east:tokyo'});
    expect(session.previewCount, isNull);
    expect(session.ready, isFalse);
    expect(session.loadFailed, isFalse);
    store.readFailure = false;
    await session.restore();
    expect(session.collected, {'jr-east:tokyo'});
  });

  test(
    'old nationwide awards stay on disk while only current book IDs are visible',
    () async {
      final expected = rawStampLines
          .expand((line) => line.stations)
          .map((s) => s.id)
          .toSet();
      const newAward = 'jr-east:ueno';
      final previous = expected.difference({newAward});
      final store = MemoryStampStore()..ids = [...previous, 'invalid'];
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      expect(session.collected, previous.intersection(stampBookStationIds));
      expect(session.collect(previous.difference(stampBookStationIds)), 0);
      expect(session.collect([newAward]), 1);
      await session.pendingSave;
      expect(store.ids.toSet(), expected);
      session.clear();
      await session.pendingSave;
      expect(store.ids, isEmpty);
    },
  );
  test(
    'preferences roundtrip stores only derived IDs and deletion survives reopen',
    () async {
      SharedPreferences.setMockInitialValues({});
      final first = StationStampSession(
        store: PreferencesStampCollectionStore(),
      );
      await first.restore();
      first.collect(['jr-east:tokyo', 'invalid']);
      await first.pendingSave;
      first.dispose();
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getKeys(), {PreferencesStampCollectionStore.key});
      expect(preferences.getStringList(PreferencesStampCollectionStore.key), [
        'jr-east:tokyo',
      ]);
      final restored = StationStampSession(
        store: PreferencesStampCollectionStore(),
      );
      await restored.restore();
      expect(restored.collected, {'jr-east:tokyo'});
      restored.clear();
      await restored.pendingSave;
      restored.dispose();
      final cleared = StationStampSession(
        store: PreferencesStampCollectionStore(),
      );
      await cleared.restore();
      expect(cleared.count, 0);
      cleared.dispose();
    },
  );
  test('persisted order survives restart, duplicates, and clearing', () async {
    final store = MemoryStampStore();
    final first = StationStampSession(store: store);
    addTearDown(first.dispose);
    await first.restore();
    first.collect(['jr-east:ueno', 'jr-east:tokyo']);
    first.collect(['jr-east:shibuya', 'jr-east:ueno']);
    await first.pendingSave;
    final restored = StationStampSession(store: store);
    addTearDown(restored.dispose);
    await restored.restore();
    expect(restored.recentlyCollected, [
      'jr-east:shibuya',
      'jr-east:tokyo',
      'jr-east:ueno',
    ]);
    restored.clear();
    await restored.pendingSave;
    expect(restored.recentlyCollected, isEmpty);
    expect(store.ids, isEmpty);
  });
  test(
    'restart restores only whitelisted unique station IDs; no auto collect',
    () async {
      final store = MemoryStampStore()
        ..ids = ['jr-east:tokyo', 'jr-east:tokyo', 'invalid'];
      final first = StationStampSession(store: store);
      addTearDown(first.dispose);
      expect(first.collect(['jr-east:ueno']), 0);
      await first.restore();
      expect(first.collected, {'jr-east:tokyo'});
      first.collect(['jr-east:ueno']);
      await first.pendingSave;
      final second = StationStampSession(store: store);
      addTearDown(second.dispose);
      await second.restore();
      expect(second.collected, {'jr-east:tokyo', 'jr-east:ueno'});
      expect(store.ids, ['jr-east:tokyo', 'jr-east:ueno']);
      second.clear();
      await second.pendingSave;
      final third = StationStampSession(store: store);
      addTearDown(third.dispose);
      await third.restore();
      expect(third.count, 0);
    },
  );
  test('failed load cannot overwrite collection; retry restores', () async {
    final store = MemoryStampStore()
      ..ids = ['jr-east:tokyo']
      ..readFailure = true;
    final session = StationStampSession(store: store);
    addTearDown(session.dispose);
    await session.restore();
    session.clear();
    session.collect(['jr-east:ueno']);
    await session.pendingSave;
    expect(session.ready, false);
    expect(session.loadFailed, true);
    expect(store.writes, isEmpty);
    expect(store.ids, ['jr-east:tokyo']);
    store.readFailure = false;
    await session.restore();
    expect(session.ready, true);
    expect(session.collected, {'jr-east:tokyo'});
  });
  test(
    'serialized writes keep collect then clear ordering and retry failed deletion',
    () async {
      final store = MemoryStampStore();
      final session = StationStampSession(store: store);
      addTearDown(session.dispose);
      await session.restore();
      session.collect(['jr-east:tokyo']);
      session.collect(['jr-east:ueno']);
      session.clear();
      await session.pendingSave;
      expect(store.ids, isEmpty);
      session.collect(['jr-east:tokyo']);
      await session.pendingSave;
      store.writeFailure = true;
      session.clear();
      await session.pendingSave;
      expect(session.saveFailed, true);
      expect(store.ids, ['jr-east:tokyo']);
      store.writeFailure = false;
      await session.retrySave();
      expect(session.saveFailed, false);
      expect(store.ids, isEmpty);
    },
  );
  test(
    'dispose during restore or queued save does not notify disposed session',
    () async {
      final store = MemoryStampStore()..barrier = Completer<void>();
      final session = StationStampSession(store: store);
      final restore = session.restore();
      session.dispose();
      store.barrier!.complete();
      await restore;
      final saving = StationStampSession(store: store);
      await saving.restore();
      saving.collect(['jr-east:tokyo']);
      saving.dispose();
      await saving.pendingSave;
    },
  );
}
