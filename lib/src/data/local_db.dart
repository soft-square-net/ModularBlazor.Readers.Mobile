import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../api/readers_api.dart';

part 'local_db.g.dart';

/// API answers kept for revalidation and offline reading.
class HttpCache extends Table {
  TextColumn get key => text()();
  TextColumn get etag => text().nullable()();
  TextColumn get body => text()();
  DateTimeColumn get storedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Posts the reader saved: the card as the API sent it, so the list shows offline.
class SavedPosts extends Table {
  TextColumn get publicId => text()();
  TextColumn get culture => text()();
  TextColumn get card => text()();
  DateTimeColumn get savedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {publicId, culture};
}

@DriftDatabase(tables: [HttpCache, SavedPosts])
class LocalDb extends _$LocalDb {
  LocalDb([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'readers'));

  @override
  int get schemaVersion => 1;

  /// Keeps the newest [keep] answers; older ones go (saved posts stay).
  Future<void> trimCache({int keep = 2000}) => customStatement(
    'DELETE FROM http_cache WHERE key NOT IN (SELECT key FROM http_cache ORDER BY stored_at DESC LIMIT ?)',
    [keep],
  );

  Stream<List<SavedPost>> watchSaved(String culture) =>
      (select(savedPosts)
            ..where((s) => s.culture.equals(culture))
            ..orderBy([(s) => OrderingTerm.desc(s.savedAt)]))
          .watch();

  Stream<bool> watchIsSaved(String publicId, String culture) => (select(
    savedPosts,
  )..where((s) => s.publicId.equals(publicId) & s.culture.equals(culture))).watch().map((rows) => rows.isNotEmpty);

  Future<void> save(String publicId, String culture, String cardJson) => into(savedPosts).insertOnConflictUpdate(
    SavedPostsCompanion.insert(publicId: publicId, culture: culture, card: cardJson, savedAt: DateTime.now().toUtc()),
  );

  Future<void> unsave(String publicId, String culture) =>
      (delete(savedPosts)..where((s) => s.publicId.equals(publicId) & s.culture.equals(culture))).go();
}

/// The API's [ResponseStore] over SQLite.
class DbResponseStore implements ResponseStore {
  DbResponseStore(this.db);
  final LocalDb db;

  @override
  Future<StoredResponse?> read(String key) async {
    final row = await (db.select(db.httpCache)..where((c) => c.key.equals(key))).getSingleOrNull();
    return row == null ? null : StoredResponse(row.etag, row.body, row.storedAt);
  }

  @override
  Future<void> write(String key, StoredResponse response) => db
      .into(db.httpCache)
      .insertOnConflictUpdate(
        HttpCacheCompanion.insert(
          key: key,
          etag: Value(response.etag),
          body: response.body,
          storedAt: response.storedAt,
        ),
      );
}
