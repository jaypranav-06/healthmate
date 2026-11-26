import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/data/database/database_helper.dart';
import 'package:healthmate/data/models/health_record.dart';
import 'package:healthmate/data/repositories/health_record_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late DatabaseHelper helper;
  late HealthRecordRepository repo;

  setUp(() {
    helper = DatabaseHelper.withPath(inMemoryDatabasePath);
    repo = HealthRecordRepository(helper);
  });

  tearDown(() async {
    repo.dispose();
    await helper.close();
  });

  final aug18 = DateTime(2026, 8, 18);
  final aug17 = DateTime(2026, 8, 17);

  test('insert then getById returns the record (Create / Read)', () async {
    final id = await repo.insert(
      HealthRecord(date: aug18, steps: 8000, calories: 400, water: 2000),
    );
    final loaded = await repo.getById(id);
    expect(loaded, isNotNull);
    expect(loaded!.steps, 8000);
    expect(loaded.date, aug18);
  });

  test('getAll orders newest date first', () async {
    await repo.insert(HealthRecord(date: aug17, steps: 1));
    await repo.insert(HealthRecord(date: aug18, steps: 2));
    final all = await repo.getAll();
    expect(all.map((r) => r.steps), [2, 1]);
  });

  test('update changes the stored values (Update)', () async {
    final id = await repo.insert(HealthRecord(date: aug18, steps: 8000));
    await repo.update(HealthRecord(id: id, date: aug18, steps: 9000));
    expect((await repo.getById(id))!.steps, 9000);
  });

  test('delete removes the record (Delete)', () async {
    final id = await repo.insert(HealthRecord(date: aug18, steps: 8000));
    expect(await repo.delete(id), 1);
    expect(await repo.getById(id), isNull);
  });

  test('getByDate returns only that date (Search)', () async {
    await repo.insert(HealthRecord(date: aug17, steps: 1));
    await repo.insert(HealthRecord(date: aug18, steps: 2));
    final result = await repo.getByDate(aug17);
    expect(result.length, 1);
    expect(result.first.steps, 1);
    expect(await repo.getByDate(DateTime(2026, 1, 1)), isEmpty);
  });

  test('getTotalsForDate sums many entries in one day', () async {
    await repo.insert(HealthRecord(date: aug18, steps: 4000, calories: 200, water: 500));
    await repo.insert(HealthRecord(date: aug18, steps: 3000, calories: 100, water: 750));
    final totals = await repo.getTotalsForDate(aug18);
    expect(totals.steps, 7000);
    expect(totals.calories, 300);
    expect(totals.water, 1250);
  });

  test('getTotalsForDate is zero for an empty day', () async {
    final totals = await repo.getTotalsForDate(aug18);
    expect(totals.hasData, isFalse);
  });

  test('getLast7Days always returns 7 entries, oldest first', () async {
    await repo.insert(HealthRecord(date: aug18, steps: 100));
    final week = await repo.getLast7Days(aug18);
    expect(week.length, 7);
    expect(week.first.date, DateTime(2026, 8, 12));
    expect(week.last.steps, 100);
    expect(week.first.hasData, isFalse);
  });

  test('changes stream fires after a write', () async {
    expectLater(repo.changes, emits(anything));
    await repo.insert(HealthRecord(date: aug18, steps: 1));
  });

  test('seeded database has dummy data including today', () async {
    final seededHelper =
        DatabaseHelper.withPath(inMemoryDatabasePath, seedOnCreate: true);
    final seededRepo = HealthRecordRepository(seededHelper);
    addTearDown(() async {
      seededRepo.dispose();
      await seededHelper.close();
    });

    expect((await seededRepo.getAll()).length, 15);
    final today = await seededRepo.getTotalsForDate(DateTime.now());
    expect(today.steps, 7850);
    expect(today.calories, 420);
    expect(today.water, 2000);
  });
}
