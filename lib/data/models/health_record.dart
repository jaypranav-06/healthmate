import '../../core/constants/db_constants.dart';
import '../../core/utils/date_utils.dart';

/// One health entry (a row of the `health_records` table).
class HealthRecord {
  const HealthRecord({
    this.id,
    required this.date,
    this.steps = 0,
    this.calories = 0,
    this.water = 0,
  });

  final int? id;
  final DateTime date;
  final int steps;
  final int calories; // kcal burned
  final int water; // ml

  /// Serialises for sqflite. `id` is omitted when null so SQLite assigns it.
  Map<String, dynamic> toMap() => {
        if (id != null) DbConstants.colId: id,
        DbConstants.colDate: AppDateUtils.toDbDate(date),
        DbConstants.colSteps: steps,
        DbConstants.colCalories: calories,
        DbConstants.colWater: water,
      };

  factory HealthRecord.fromMap(Map<String, dynamic> map) => HealthRecord(
        id: map[DbConstants.colId] as int?,
        date: AppDateUtils.fromDbDate(map[DbConstants.colDate] as String),
        steps: map[DbConstants.colSteps] as int,
        calories: map[DbConstants.colCalories] as int,
        water: map[DbConstants.colWater] as int,
      );

  HealthRecord copyWith({
    int? id,
    DateTime? date,
    int? steps,
    int? calories,
    int? water,
  }) =>
      HealthRecord(
        id: id ?? this.id,
        date: date ?? this.date,
        steps: steps ?? this.steps,
        calories: calories ?? this.calories,
        water: water ?? this.water,
      );

  @override
  bool operator ==(Object other) =>
      other is HealthRecord &&
      other.id == id &&
      AppDateUtils.isSameDay(other.date, date) &&
      other.steps == steps &&
      other.calories == calories &&
      other.water == water;

  @override
  int get hashCode =>
      Object.hash(id, AppDateUtils.toDbDate(date), steps, calories, water);

  @override
  String toString() =>
      'HealthRecord(id: $id, date: ${AppDateUtils.toDbDate(date)}, '
      'steps: $steps, calories: $calories, water: $water)';
}
