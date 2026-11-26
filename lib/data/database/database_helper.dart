import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/constants/db_constants.dart';
import 'seed_data.dart';

/// Opens the SQLite database lazily, creates the schema and seeds dummy data.
/// Contains no business logic - that belongs to the repository / ViewModels.
class DatabaseHelper {
  DatabaseHelper._(this._path, this._seedOnCreate);

  /// App-wide singleton: real file on disk, seeded with dummy data.
  static final DatabaseHelper instance = DatabaseHelper._(null, true);

  /// For tests: custom path (e.g. `inMemoryDatabasePath`), optional seeding.
  DatabaseHelper.withPath(String path, {bool seedOnCreate = false})
      : _path = path,
        _seedOnCreate = seedOnCreate;

  final String? _path;
  final bool _seedOnCreate;
  Database? _db;

  Future<Database> get database async => _db ??= await _initDb();

  Future<Database> _initDb() async {
    final path = _path ?? join(await getDatabasesPath(), DbConstants.dbName);
    return openDatabase(
      path,
      version: DbConstants.dbVersion,
      onCreate: _onCreate,
      // Future schema changes go here, e.g.:
      // onUpgrade: (db, oldV, newV) async { ... ALTER TABLE ... },
    );
  }

  /// Runs once, the first time the database file is created.
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbConstants.table} (
        ${DbConstants.colId}       INTEGER PRIMARY KEY AUTOINCREMENT,
        ${DbConstants.colDate}     TEXT    NOT NULL,
        ${DbConstants.colSteps}    INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colCalories} INTEGER NOT NULL DEFAULT 0,
        ${DbConstants.colWater}    INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_${DbConstants.table}_date '
      'ON ${DbConstants.table}(${DbConstants.colDate})',
    );

    if (_seedOnCreate) {
      // One batch = one transaction: fast, and all-or-nothing.
      final batch = db.batch();
      for (final record in buildSeedRecords(DateTime.now())) {
        batch.insert(DbConstants.table, record.toMap());
      }
      await batch.commit(noResult: true);
    }
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
