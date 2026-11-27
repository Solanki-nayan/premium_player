import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:premium_player/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  SongsCompanion song(String uri, {String title = 'Song'}) =>
      SongsCompanion.insert(
        sourceKind: SourceKind.mediastore,
        sourceUri: uri,
        title: title,
      );

  test('inserts and reads a song with defaults', () async {
    final id = await db.into(db.songs).insert(song('content://1'));
    final row = await (db.select(db.songs)..where((s) => s.id.equals(id))).getSingle();
    expect(row.title, 'Song');
    expect(row.sourceKind, SourceKind.mediastore);
    expect(row.isMissing, isFalse);
    expect(row.hasEmbeddedLyrics, isFalse);
    expect(row.durationMs, 0);
  });

  test('(source_kind, source_uri) is unique', () async {
    await db.into(db.songs).insert(song('content://1'));
    expect(
      () => db.into(db.songs).insert(song('content://1')),
      throwsA(isA<Exception>()), // SqliteException (UNIQUE constraint)
    );
    // Same URI under a different source kind is a different file.
    await db.into(db.songs).insert(SongsCompanion.insert(
          sourceKind: SourceKind.saf,
          sourceUri: 'content://1',
          title: 'Other',
        ));
  });

  test('deleting a song cascades to favorites and playlist entries', () async {
    final songId = await db.into(db.songs).insert(song('content://1'));
    final plId = await db.into(db.playlists).insert(
          PlaylistsCompanion.insert(name: 'P'),
        );
    await db.into(db.favorites).insert(FavoritesCompanion.insert(songId: songId));
    await db.into(db.playlistEntries).insert(PlaylistEntriesCompanion.insert(
          playlistId: plId,
          songId: songId,
          orderKey: 'a0',
        ));

    await (db.delete(db.songs)..where((s) => s.id.equals(songId))).go();

    expect(await db.select(db.favorites).get(), isEmpty);
    expect(await db.select(db.playlistEntries).get(), isEmpty);
  });

  test('playlist kind defaults to manual', () async {
    final id = await db.into(db.playlists).insert(
          PlaylistsCompanion.insert(name: 'Mix'),
        );
    final p = await (db.select(db.playlists)..where((t) => t.id.equals(id))).getSingle();
    expect(p.kind, PlaylistKind.manual);
  });

  test('settings upsert round-trips', () async {
    expect(await db.readSetting('k'), isNull);
    await db.writeSetting('k', '{"v":1,"x":true}');
    await db.writeSetting('k', '{"v":1,"x":false}');
    expect(await db.readSetting('k'), '{"v":1,"x":false}');
  });
}
