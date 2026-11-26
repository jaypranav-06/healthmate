/// Database name, version, table and column identifiers.
///
/// Keeping them in one place avoids typos in raw SQL strings.
class DbConstants {
  DbConstants._();

  static const String dbName = 'healthmate.db';
  static const int dbVersion = 1;

  static const String table = 'health_records';
  static const String colId = 'id';
  static const String colDate = 'date';
  static const String colSteps = 'steps';
  static const String colCalories = 'calories';
  static const String colWater = 'water';
}
