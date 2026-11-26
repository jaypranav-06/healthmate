import '../models/health_record.dart';

/// Dummy records for first-launch testing: 15 records over the last 14 days.
/// Today has two entries (morning + evening) so the dashboard SUM is visible
/// and it demonstrates "many entries per day".
List<HealthRecord> buildSeedRecords(DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  DateTime ago(int days) => DateTime(today.year, today.month, today.day - days);

  return [
    // Today: totals 7850 steps / 420 kcal / 2000 ml
    HealthRecord(date: today, steps: 4200, calories: 210, water: 800),
    HealthRecord(date: today, steps: 3650, calories: 210, water: 1200),
    HealthRecord(date: ago(1), steps: 10230, calories: 510, water: 2400),
    HealthRecord(date: ago(2), steps: 6400, calories: 350, water: 1800),
    HealthRecord(date: ago(3), steps: 8900, calories: 460, water: 2200),
    HealthRecord(date: ago(4), steps: 12050, calories: 610, water: 2800),
    HealthRecord(date: ago(5), steps: 4300, calories: 240, water: 1500),
    HealthRecord(date: ago(6), steps: 9100, calories: 470, water: 2100),
    HealthRecord(date: ago(7), steps: 7600, calories: 390, water: 2000),
    HealthRecord(date: ago(8), steps: 11200, calories: 560, water: 2600),
    HealthRecord(date: ago(9), steps: 5200, calories: 280, water: 1700),
    HealthRecord(date: ago(10), steps: 8300, calories: 430, water: 2300),
    HealthRecord(date: ago(11), steps: 9800, calories: 500, water: 2500),
    HealthRecord(date: ago(12), steps: 6900, calories: 360, water: 1900),
    HealthRecord(date: ago(13), steps: 7400, calories: 380, water: 2000),
  ];
}
