import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

enum SourceKind { mediastore, saf, iosLibrary, appImport }

enum PlaylistKind { manual, smart }

enum RootKind { safTree, iosBookmark, appImportDir }

// ---------------------------------------------------------------- Library

class Artists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get sortName => text().withDefault(const Constant(''))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {name},
      ];
}

class Albums extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  IntColumn get albumArtistId =>
      integer().nullable().references(Artists, #id)();
  IntColumn get year => integer().nullable()();
  TextColumn get artworkKey => text().nullable()();
}

class Genres extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
        {name},
      ];
}

@TableIndex(name: 'idx_songs_album', columns: {#albumId})
@TableIndex(name: 'idx_songs_artist', columns: {#artistId})
@TableIndex(name: 'idx_songs_title', columns: {#title})
class Songs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get sourceKind => textEnum<SourceKind>()();
  TextColumn get sourceUri => text()();
  // MediaStore id, persisted URI, or iOS persistent id. Preferred identity.
  TextColumn get platformId => text().nullable()();
  TextColumn get relativePath => text().nullable()();
  IntColumn get folderId => integer().nullable()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  DateTimeColumn get modifiedAt => dateTime().nullable()();
  // Hash of first/last chunks; used for duplicate and move detection.
  TextColumn get partialHash => text().nullable()();
  TextColumn get title => text()();
  IntColumn get artistId => integer().nullable().references(Artists, #id)();
  IntColumn get albumId => integer().nullable().references(Albums, #id)();
  IntColumn get trackNo => integer().nullable()();
  IntColumn get discNo => integer().nullable()();
  IntColumn get year => integer().nullable()();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  TextColumn get codec => text().nullable()();
  IntColumn get bitrate => integer().nullable()();
  IntColumn get sampleRate => integer().nullable()();
  IntColumn get bitDepth => integer().nullable()();
  IntColumn get channels => integer().nullable()();
  RealColumn get replaygainTrack => real().nullable()();
  RealColumn get replaygainAlbum => real().nullable()();
  BoolColumn get hasEmbeddedLyrics =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get dateAdded => dateTime().withDefault(currentDateAndTime)();
  // Missing files are flagged first and purged after a grace period so
  // playlists/stats survive transient unmounts (SD cards).
  BoolColumn get isMissing => boolean().withDefault(const Constant(false))();
  BoolColumn get isExcluded => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
        {sourceKind, sourceUri},
      ];
}

class SongGenres extends Table {
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  IntColumn get genreId =>
      integer().references(Genres, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column> get primaryKey => {songId, genreId};
}

class LibraryRoots extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => textEnum<RootKind>()();
  // SAF tree URI (as UTF-8) or iOS security-scoped bookmark data.
  BlobColumn get uriOrBookmark => blob()();
  BoolColumn get isExcluded => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastScanAt => dateTime().nullable()();
}

// ------------------------------------------------------------ Organisation

class Favorites extends Table {
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {songId};
}

class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get kind =>
      textEnum<PlaylistKind>().withDefault(const Constant('manual'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class PlaylistEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId =>
      integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  IntColumn get songId =>
      integer().references(Songs, #id, onDelete: KeyAction.cascade)();
  // Fractional-index string so reordering never rewrites the whole list.
  TextColumn get orderKey => text()();
}

// ---------------------------------------------------------------- Settings

@DataClassName('AppSetting')
class AppSettings extends Table {
  @override
  String get tableName => 'settings';

  TextColumn get key => text()();
  // JSON, carries its own version field for migrations without schema change.
  TextColumn get valueJson => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Artists,
    Albums,
    Genres,
    Songs,
    SongGenres,
    LibraryRoots,
    Favorites,
    Playlists,
    PlaylistEntries,
    AppSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'player'));

  /// Bump on every schema change and add a step to [migration].
  /// Later phases add: play_events, song_stats, queue_*, bookmarks,
  /// eq_presets, eq_assignments, dsp_profiles, spatial_presets, lyrics_refs,
  /// smart_rules.
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // Phase 1 is schema v1: nothing to migrate yet. Each future version
          // adds an explicit `if (from < N)` step plus a migration test.
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  // ---- settings helpers (JSON blobs) ----

  Future<String?> readSetting(String key) async {
    final row = await (select(appSettings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.valueJson;
  }

  Future<void> writeSetting(String key, String valueJson) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, valueJson: valueJson),
    );
  }
}
