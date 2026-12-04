// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $HttpCacheTable extends HttpCache with TableInfo<$HttpCacheTable, HttpCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HttpCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etagMeta = const VerificationMeta('etag');
  @override
  late final GeneratedColumn<String> etag = GeneratedColumn<String>(
    'etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedAtMeta = const VerificationMeta('storedAt');
  @override
  late final GeneratedColumn<DateTime> storedAt = GeneratedColumn<DateTime>(
    'stored_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, etag, body, storedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'http_cache';
  @override
  VerificationContext validateIntegrity(Insertable<HttpCacheData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(_keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('etag')) {
      context.handle(_etagMeta, etag.isAcceptableOrUnknown(data['etag']!, _etagMeta));
    }
    if (data.containsKey('body')) {
      context.handle(_bodyMeta, body.isAcceptableOrUnknown(data['body']!, _bodyMeta));
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('stored_at')) {
      context.handle(_storedAtMeta, storedAt.isAcceptableOrUnknown(data['stored_at']!, _storedAtMeta));
    } else if (isInserting) {
      context.missing(_storedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  HttpCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HttpCacheData(
      key: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      etag: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}etag']),
      body: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}body'])!,
      storedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}stored_at'])!,
    );
  }

  @override
  $HttpCacheTable createAlias(String alias) {
    return $HttpCacheTable(attachedDatabase, alias);
  }
}

class HttpCacheData extends DataClass implements Insertable<HttpCacheData> {
  final String key;
  final String? etag;
  final String body;
  final DateTime storedAt;
  const HttpCacheData({required this.key, this.etag, required this.body, required this.storedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || etag != null) {
      map['etag'] = Variable<String>(etag);
    }
    map['body'] = Variable<String>(body);
    map['stored_at'] = Variable<DateTime>(storedAt);
    return map;
  }

  HttpCacheCompanion toCompanion(bool nullToAbsent) {
    return HttpCacheCompanion(
      key: Value(key),
      etag: etag == null && nullToAbsent ? const Value.absent() : Value(etag),
      body: Value(body),
      storedAt: Value(storedAt),
    );
  }

  factory HttpCacheData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HttpCacheData(
      key: serializer.fromJson<String>(json['key']),
      etag: serializer.fromJson<String?>(json['etag']),
      body: serializer.fromJson<String>(json['body']),
      storedAt: serializer.fromJson<DateTime>(json['storedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'etag': serializer.toJson<String?>(etag),
      'body': serializer.toJson<String>(body),
      'storedAt': serializer.toJson<DateTime>(storedAt),
    };
  }

  HttpCacheData copyWith({String? key, Value<String?> etag = const Value.absent(), String? body, DateTime? storedAt}) =>
      HttpCacheData(
        key: key ?? this.key,
        etag: etag.present ? etag.value : this.etag,
        body: body ?? this.body,
        storedAt: storedAt ?? this.storedAt,
      );
  HttpCacheData copyWithCompanion(HttpCacheCompanion data) {
    return HttpCacheData(
      key: data.key.present ? data.key.value : this.key,
      etag: data.etag.present ? data.etag.value : this.etag,
      body: data.body.present ? data.body.value : this.body,
      storedAt: data.storedAt.present ? data.storedAt.value : this.storedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HttpCacheData(')
          ..write('key: $key, ')
          ..write('etag: $etag, ')
          ..write('body: $body, ')
          ..write('storedAt: $storedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, etag, body, storedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HttpCacheData &&
          other.key == this.key &&
          other.etag == this.etag &&
          other.body == this.body &&
          other.storedAt == this.storedAt);
}

class HttpCacheCompanion extends UpdateCompanion<HttpCacheData> {
  final Value<String> key;
  final Value<String?> etag;
  final Value<String> body;
  final Value<DateTime> storedAt;
  final Value<int> rowid;
  const HttpCacheCompanion({
    this.key = const Value.absent(),
    this.etag = const Value.absent(),
    this.body = const Value.absent(),
    this.storedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HttpCacheCompanion.insert({
    required String key,
    this.etag = const Value.absent(),
    required String body,
    required DateTime storedAt,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       body = Value(body),
       storedAt = Value(storedAt);
  static Insertable<HttpCacheData> custom({
    Expression<String>? key,
    Expression<String>? etag,
    Expression<String>? body,
    Expression<DateTime>? storedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (etag != null) 'etag': etag,
      if (body != null) 'body': body,
      if (storedAt != null) 'stored_at': storedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HttpCacheCompanion copyWith({
    Value<String>? key,
    Value<String?>? etag,
    Value<String>? body,
    Value<DateTime>? storedAt,
    Value<int>? rowid,
  }) {
    return HttpCacheCompanion(
      key: key ?? this.key,
      etag: etag ?? this.etag,
      body: body ?? this.body,
      storedAt: storedAt ?? this.storedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (etag.present) {
      map['etag'] = Variable<String>(etag.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (storedAt.present) {
      map['stored_at'] = Variable<DateTime>(storedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HttpCacheCompanion(')
          ..write('key: $key, ')
          ..write('etag: $etag, ')
          ..write('body: $body, ')
          ..write('storedAt: $storedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedPostsTable extends SavedPosts with TableInfo<$SavedPostsTable, SavedPost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedPostsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _publicIdMeta = const VerificationMeta('publicId');
  @override
  late final GeneratedColumn<String> publicId = GeneratedColumn<String>(
    'public_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cultureMeta = const VerificationMeta('culture');
  @override
  late final GeneratedColumn<String> culture = GeneratedColumn<String>(
    'culture',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardMeta = const VerificationMeta('card');
  @override
  late final GeneratedColumn<String> card = GeneratedColumn<String>(
    'card',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta('savedAt');
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [publicId, culture, card, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_posts';
  @override
  VerificationContext validateIntegrity(Insertable<SavedPost> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('public_id')) {
      context.handle(_publicIdMeta, publicId.isAcceptableOrUnknown(data['public_id']!, _publicIdMeta));
    } else if (isInserting) {
      context.missing(_publicIdMeta);
    }
    if (data.containsKey('culture')) {
      context.handle(_cultureMeta, culture.isAcceptableOrUnknown(data['culture']!, _cultureMeta));
    } else if (isInserting) {
      context.missing(_cultureMeta);
    }
    if (data.containsKey('card')) {
      context.handle(_cardMeta, card.isAcceptableOrUnknown(data['card']!, _cardMeta));
    } else if (isInserting) {
      context.missing(_cardMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(_savedAtMeta, savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta));
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {publicId, culture};
  @override
  SavedPost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedPost(
      publicId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}public_id'])!,
      culture: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}culture'])!,
      card: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}card'])!,
      savedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}saved_at'])!,
    );
  }

  @override
  $SavedPostsTable createAlias(String alias) {
    return $SavedPostsTable(attachedDatabase, alias);
  }
}

class SavedPost extends DataClass implements Insertable<SavedPost> {
  final String publicId;
  final String culture;
  final String card;
  final DateTime savedAt;
  const SavedPost({required this.publicId, required this.culture, required this.card, required this.savedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['public_id'] = Variable<String>(publicId);
    map['culture'] = Variable<String>(culture);
    map['card'] = Variable<String>(card);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  SavedPostsCompanion toCompanion(bool nullToAbsent) {
    return SavedPostsCompanion(
      publicId: Value(publicId),
      culture: Value(culture),
      card: Value(card),
      savedAt: Value(savedAt),
    );
  }

  factory SavedPost.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedPost(
      publicId: serializer.fromJson<String>(json['publicId']),
      culture: serializer.fromJson<String>(json['culture']),
      card: serializer.fromJson<String>(json['card']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'publicId': serializer.toJson<String>(publicId),
      'culture': serializer.toJson<String>(culture),
      'card': serializer.toJson<String>(card),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  SavedPost copyWith({String? publicId, String? culture, String? card, DateTime? savedAt}) => SavedPost(
    publicId: publicId ?? this.publicId,
    culture: culture ?? this.culture,
    card: card ?? this.card,
    savedAt: savedAt ?? this.savedAt,
  );
  SavedPost copyWithCompanion(SavedPostsCompanion data) {
    return SavedPost(
      publicId: data.publicId.present ? data.publicId.value : this.publicId,
      culture: data.culture.present ? data.culture.value : this.culture,
      card: data.card.present ? data.card.value : this.card,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedPost(')
          ..write('publicId: $publicId, ')
          ..write('culture: $culture, ')
          ..write('card: $card, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(publicId, culture, card, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedPost &&
          other.publicId == this.publicId &&
          other.culture == this.culture &&
          other.card == this.card &&
          other.savedAt == this.savedAt);
}

class SavedPostsCompanion extends UpdateCompanion<SavedPost> {
  final Value<String> publicId;
  final Value<String> culture;
  final Value<String> card;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const SavedPostsCompanion({
    this.publicId = const Value.absent(),
    this.culture = const Value.absent(),
    this.card = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedPostsCompanion.insert({
    required String publicId,
    required String culture,
    required String card,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : publicId = Value(publicId),
       culture = Value(culture),
       card = Value(card),
       savedAt = Value(savedAt);
  static Insertable<SavedPost> custom({
    Expression<String>? publicId,
    Expression<String>? culture,
    Expression<String>? card,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (publicId != null) 'public_id': publicId,
      if (culture != null) 'culture': culture,
      if (card != null) 'card': card,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedPostsCompanion copyWith({
    Value<String>? publicId,
    Value<String>? culture,
    Value<String>? card,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return SavedPostsCompanion(
      publicId: publicId ?? this.publicId,
      culture: culture ?? this.culture,
      card: card ?? this.card,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (publicId.present) {
      map['public_id'] = Variable<String>(publicId.value);
    }
    if (culture.present) {
      map['culture'] = Variable<String>(culture.value);
    }
    if (card.present) {
      map['card'] = Variable<String>(card.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedPostsCompanion(')
          ..write('publicId: $publicId, ')
          ..write('culture: $culture, ')
          ..write('card: $card, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDb extends GeneratedDatabase {
  _$LocalDb(QueryExecutor e) : super(e);
  $LocalDbManager get managers => $LocalDbManager(this);
  late final $HttpCacheTable httpCache = $HttpCacheTable(this);
  late final $SavedPostsTable savedPosts = $SavedPostsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [httpCache, savedPosts];
}

typedef $$HttpCacheTableCreateCompanionBuilder = HttpCacheCompanion Function({
  required String key,
  Value<String?> etag,
  required String body,
  required DateTime storedAt,
  Value<int> rowid,
});
typedef $$HttpCacheTableUpdateCompanionBuilder = HttpCacheCompanion Function({
  Value<String> key,
  Value<String?> etag,
  Value<String> body,
  Value<DateTime> storedAt,
  Value<int> rowid,
});

class $$HttpCacheTableFilterComposer extends Composer<_$LocalDb, $HttpCacheTable> {
  $$HttpCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get etag => $composableBuilder(column: $table.etag, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get body => $composableBuilder(column: $table.body, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => ColumnFilters(column));
}

class $$HttpCacheTableOrderingComposer extends Composer<_$LocalDb, $HttpCacheTable> {
  $$HttpCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get etag =>
      $composableBuilder(column: $table.etag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get storedAt =>
      $composableBuilder(column: $table.storedAt, builder: (column) => ColumnOrderings(column));
}

class $$HttpCacheTableAnnotationComposer extends Composer<_$LocalDb, $HttpCacheTable> {
  $$HttpCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key => $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get etag => $composableBuilder(column: $table.etag, builder: (column) => column);

  GeneratedColumn<String> get body => $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get storedAt => $composableBuilder(column: $table.storedAt, builder: (column) => column);
}

class $$HttpCacheTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $HttpCacheTable,
          HttpCacheData,
          $$HttpCacheTableFilterComposer,
          $$HttpCacheTableOrderingComposer,
          $$HttpCacheTableAnnotationComposer,
          $$HttpCacheTableCreateCompanionBuilder,
          $$HttpCacheTableUpdateCompanionBuilder,
          (HttpCacheData, BaseReferences<_$LocalDb, $HttpCacheTable, HttpCacheData>),
          HttpCacheData,
          PrefetchHooks Function()
        > {
  $$HttpCacheTableTableManager(_$LocalDb db, $HttpCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$HttpCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$HttpCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$HttpCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String?> etag = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<DateTime> storedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => HttpCacheCompanion(key: key, etag: etag, body: body, storedAt: storedAt, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            Value<String?> etag = const Value.absent(),
            required String body,
            required DateTime storedAt,
            Value<int> rowid = const Value.absent(),
          }) => HttpCacheCompanion.insert(key: key, etag: etag, body: body, storedAt: storedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$HttpCacheTable, HttpCacheData>(table),
                  BaseReferences<_$LocalDb, $HttpCacheTable, HttpCacheData>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HttpCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $HttpCacheTable,
      HttpCacheData,
      $$HttpCacheTableFilterComposer,
      $$HttpCacheTableOrderingComposer,
      $$HttpCacheTableAnnotationComposer,
      $$HttpCacheTableCreateCompanionBuilder,
      $$HttpCacheTableUpdateCompanionBuilder,
      (HttpCacheData, BaseReferences<_$LocalDb, $HttpCacheTable, HttpCacheData>),
      HttpCacheData,
      PrefetchHooks Function()
    >;
typedef $$SavedPostsTableCreateCompanionBuilder = SavedPostsCompanion Function({
  required String publicId,
  required String culture,
  required String card,
  required DateTime savedAt,
  Value<int> rowid,
});
typedef $$SavedPostsTableUpdateCompanionBuilder = SavedPostsCompanion Function({
  Value<String> publicId,
  Value<String> culture,
  Value<String> card,
  Value<DateTime> savedAt,
  Value<int> rowid,
});

class $$SavedPostsTableFilterComposer extends Composer<_$LocalDb, $SavedPostsTable> {
  $$SavedPostsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get culture =>
      $composableBuilder(column: $table.culture, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get card => $composableBuilder(column: $table.card, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => ColumnFilters(column));
}

class $$SavedPostsTableOrderingComposer extends Composer<_$LocalDb, $SavedPostsTable> {
  $$SavedPostsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get publicId =>
      $composableBuilder(column: $table.publicId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get culture =>
      $composableBuilder(column: $table.culture, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get card =>
      $composableBuilder(column: $table.card, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => ColumnOrderings(column));
}

class $$SavedPostsTableAnnotationComposer extends Composer<_$LocalDb, $SavedPostsTable> {
  $$SavedPostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get publicId => $composableBuilder(column: $table.publicId, builder: (column) => column);

  GeneratedColumn<String> get culture => $composableBuilder(column: $table.culture, builder: (column) => column);

  GeneratedColumn<String> get card => $composableBuilder(column: $table.card, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt => $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$SavedPostsTableTableManager
    extends
        RootTableManager<
          _$LocalDb,
          $SavedPostsTable,
          SavedPost,
          $$SavedPostsTableFilterComposer,
          $$SavedPostsTableOrderingComposer,
          $$SavedPostsTableAnnotationComposer,
          $$SavedPostsTableCreateCompanionBuilder,
          $$SavedPostsTableUpdateCompanionBuilder,
          (SavedPost, BaseReferences<_$LocalDb, $SavedPostsTable, SavedPost>),
          SavedPost,
          PrefetchHooks Function()
        > {
  $$SavedPostsTableTableManager(_$LocalDb db, $SavedPostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SavedPostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SavedPostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SavedPostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> publicId = const Value.absent(),
            Value<String> culture = const Value.absent(),
            Value<String> card = const Value.absent(),
            Value<DateTime> savedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SavedPostsCompanion(publicId: publicId, culture: culture, card: card, savedAt: savedAt, rowid: rowid),
          createCompanionCallback:
              ({
                required String publicId,
                required String culture,
                required String card,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => SavedPostsCompanion.insert(
                publicId: publicId,
                culture: culture,
                card: card,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedPostsTable, SavedPost>(table),
                  BaseReferences<_$LocalDb, $SavedPostsTable, SavedPost>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedPostsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDb,
      $SavedPostsTable,
      SavedPost,
      $$SavedPostsTableFilterComposer,
      $$SavedPostsTableOrderingComposer,
      $$SavedPostsTableAnnotationComposer,
      $$SavedPostsTableCreateCompanionBuilder,
      $$SavedPostsTableUpdateCompanionBuilder,
      (SavedPost, BaseReferences<_$LocalDb, $SavedPostsTable, SavedPost>),
      SavedPost,
      PrefetchHooks Function()
    >;

class $LocalDbManager {
  final _$LocalDb _db;
  $LocalDbManager(this._db);
  $$HttpCacheTableTableManager get httpCache => $$HttpCacheTableTableManager(_db, _db.httpCache);
  $$SavedPostsTableTableManager get savedPosts => $$SavedPostsTableTableManager(_db, _db.savedPosts);
}
