import 'dart:async';

import '../../core/constants/db_constants.dart';
import '../../core/utils/date_utils.dart';
import '../database/database_helper.dart';
import '../models/daily_totals.dart';
import '../models/health_record.dart';

/// All SQL lives here. Every query uses `?` placeholders (`whereArgs`) -
/// values are never concatenated into SQL, which prevents SQL injection.
///
/// After every write the repository emits on [changes], so ViewModels can
/// reload themselves without the UI having to remember to refresh them.
class HealthRecordRepository {
  HealthRecordRepository(this._helper);

  final DatabaseHelper _helper;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Fires after any insert / update / delete.
  Stream<void> get changes => _changes.stream;

  void dispose() => _changes.close();

  void _notify() {
    if (!_changes.isClosed) _changes.add(null);
  }

  // ---- Create ----

  Future<int> insert(HealthRecord record) async {
    final db = await _helper.database;
    final id = await db.insert(DbConstants.table, record.toMap());
    _notify();
    return id;
  }

  // ---- Read ----

  Future<List<HealthRecord>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(
      DbConstants.table,
      orderBy: '${DbConstants.colDate} DESC, ${DbConstants.colId} DESC',
    );
    return rows.map(HealthRecord.fromMap).toList();
  }

  Future<HealthRecord?> getById(int id) async {
    final db = await _helper.database;
    final rows = await db.query(
      DbConstants.table,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : HealthRecord.fromMap(rows.first);
  }

  /// Search by date.
  Future<List<HealthRecord>> getByDate(DateTime date) async {
    final db = await _helper.database;
    final rows = await db.query(
      DbConstants.table,
      where: '${DbConstants.colDate} = ?',
      whereArgs: [AppDateUtils.toDbDate(date)],
      orderBy: '${DbConstants.colId} DESC',
    );
    return rows.map(HealthRecord.fromMap).toList();
  }

  Future<List<HealthRecord>> getByRange(DateTime from, DateTime to) async {
    final db = await _helper.database;
    final rows = await db.query(
      DbConstants.table,
      where: '${DbConstants.colDate} BETWEEN ? AND ?',
      whereArgs: [AppDateUtils.toDbDate(from), AppDateUtils.toDbDate(to)],
      orderBy: '${DbConstants.colDate} DESC, ${DbConstants.colId} DESC',
    );
    return rows.map(HealthRecord.fromMap).toList();
  }

  /// Dashboard totals: many entries per day are summed.
  Future<DailyTotals> getTotalsForDate(DateTime date) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(${DbConstants.colSteps}), 0)    AS steps, '
      '       COALESCE(SUM(${DbConstants.colCalories}), 0) AS calories, '
      '       COALESCE(SUM(${DbConstants.colWater}), 0)    AS water '
      'FROM ${DbConstants.table} WHERE ${DbConstants.colDate} = ?',
      [AppDateUtils.toDbDate(date)],
    );
    final row = rows.first;
    return DailyTotals(
      date: AppDateUtils.dateOnly(date),
      steps: (row['steps'] as num).toInt(),
      calories: (row['calories'] as num).toInt(),
      water: (row['water'] as num).toInt(),
    );
  }

  /// Totals for the 7 days ending on [today] (oldest first). Days without
  /// entries are filled with zeros so a chart always has 7 bars.
  Future<List<DailyTotals>> getLast7Days([DateTime? today]) async {
    final end = AppDateUtils.dateOnly(today ?? DateTime.now());
    final start = DateTime(end.year, end.month, end.day - 6);
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT ${DbConstants.colDate} AS date, '
      '       SUM(${DbConstants.colSteps})    AS steps, '
      '       SUM(${DbConstants.colCalories}) AS calories, '
      '       SUM(${DbConstants.colWater})    AS water '
      'FROM ${DbConstants.table} '
      'WHERE ${DbConstants.colDate} BETWEEN ? AND ? '
      'GROUP BY ${DbConstants.colDate}',
      [AppDateUtils.toDbDate(start), AppDateUtils.toDbDate(end)],
    );
    final byDate = {
      for (final r in rows)
        r['date'] as String: DailyTotals(
          date: AppDateUtils.fromDbDate(r['date'] as String),
          steps: (r['steps'] as num).toInt(),
          calories: (r['calories'] as num).toInt(),
          water: (r['water'] as num).toInt(),
        ),
    };
    return List.generate(7, (i) {
      final day = DateTime(start.year, start.month, start.day + i);
      return byDate[AppDateUtils.toDbDate(day)] ?? DailyTotals.empty(day);
    });
  }

  // ---- Update ----

  Future<int> update(HealthRecord record) async {
    final db = await _helper.database;
    final count = await db.update(
      DbConstants.table,
      record.toMap(),
      where: '${DbConstants.colId} = ?',
      whereArgs: [record.id],
    );
    _notify();
    return count;
  }

  // ---- Delete ----

  Future<int> delete(int id) async {
    final db = await _helper.database;
    final count = await db.delete(
      DbConstants.table,
      where: '${DbConstants.colId} = ?',
      whereArgs: [id],
    );
    _notify();
    return count;
  }
}
