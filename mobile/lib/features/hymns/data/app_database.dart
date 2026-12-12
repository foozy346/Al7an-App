import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Cached catalogue of stages, occasions and published hymns.
class CachedStages extends Table {
  TextColumn get id => text()();
  TextColumn get nameAr => text().named('name_ar')();
  TextColumn get nameEn => text().named('name_en').nullable()();
  TextColumn get description => text().nullable()();
  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();
  BoolColumn get isActive =>
      boolean().named('is_active').withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedOccasions extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text().withDefault(const Constant('annual'))();
  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class CachedHymns extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get stageId => text().named('stage_id')();
  TextColumn get occasionId => text().named('occasion_id').nullable()();
  TextColumn get audioPath => text().named('audio_path').nullable()();
  TextColumn get copticText =>
      text().named('coptic_text').withDefault(const Constant(''))();
  TextColumn get transliteration => text().withDefault(const Constant(''))();
  TextColumn get arabicText =>
      text().named('arabic_text').withDefault(const Constant(''))();
  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();
  BoolColumn get isPublished =>
      boolean().named('is_published').withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime().named('updated_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Local download bookkeeping. Files themselves live in the app documents
/// directory; this table only records what should be on disk.
class CachedDownloads extends Table {
  TextColumn get hymnId => text().named('hymn_id')();
  TextColumn get audioPath => text().named('audio_path').nullable()();
  TextColumn get localPath => text().named('local_path').nullable()();
  IntColumn get fileSizeBytes =>
      integer().named('file_size_bytes').withDefault(const Constant(0))();
  IntColumn get receivedBytes =>
      integer().named('received_bytes').withDefault(const Constant(0))();
  TextColumn get state => text().withDefault(const Constant('queued'))();
  TextColumn get errorMessage => text().named('error_message').nullable()();
  DateTimeColumn get updatedAt =>
      dateTime().named('updated_at').withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt =>
      dateTime().named('completed_at').nullable()();

  @override
  Set<Column> get primaryKey => {hymnId};
}

/// Small key/value store for user preferences (font size, column visibility).
class LocalSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    CachedStages,
    CachedOccasions,
    CachedHymns,
    CachedDownloads,
    LocalSettings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.defaults() : super(driftDatabase(name: 'al7an_library'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
