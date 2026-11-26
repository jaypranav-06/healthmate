/// Daily goals, validation limits and other app-wide numbers.
class AppConstants {
  AppConstants._();

  // Daily goals (used for progress rings on the dashboard).
  static const int dailyStepsGoal = 10000;
  static const int dailyCaloriesGoal = 500;
  static const int dailyWaterGoal = 2500; // ml

  // Validation limits (justified in the report: physiologically plausible
  // upper bounds for a single day).
  static const int maxSteps = 100000;
  static const int maxCalories = 10000;
  static const int maxWater = 10000; // ml

  // Quick-add button on the dashboard.
  static const int quickWaterMl = 250;
}
