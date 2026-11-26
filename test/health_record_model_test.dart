import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/data/models/health_record.dart';

void main() {
  final record = HealthRecord(
    id: 3,
    date: DateTime(2026, 8, 18),
    steps: 8000,
    calories: 400,
    water: 2000,
  );

  test('toMap stores date as yyyy-MM-dd', () {
    expect(record.toMap(), {
      'id': 3,
      'date': '2026-08-18',
      'steps': 8000,
      'calories': 400,
      'water': 2000,
    });
  });

  test('toMap omits id when null', () {
    final map = HealthRecord(date: DateTime(2026, 8, 18)).toMap();
    expect(map.containsKey('id'), isFalse);
  });

  test('fromMap(toMap) round-trips', () {
    expect(HealthRecord.fromMap(record.toMap()), record);
  });

  test('copyWith changes only the given fields', () {
    final updated = record.copyWith(steps: 9000);
    expect(updated.steps, 9000);
    expect(updated.water, record.water);
    expect(updated.id, record.id);
  });
}
