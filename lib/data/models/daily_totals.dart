/// Sum of all records for one day (result of a `SUM ... GROUP BY date` query).
class DailyTotals {
  const DailyTotals({
    required this.date,
    this.steps = 0,
    this.calories = 0,
    this.water = 0,
  });

  /// A day with no entries.
  const DailyTotals.empty(this.date)
      : steps = 0,
        calories = 0,
        water = 0;

  final DateTime date;
  final int steps;
  final int calories;
  final int water;

  bool get hasData => steps > 0 || calories > 0 || water > 0;
}
