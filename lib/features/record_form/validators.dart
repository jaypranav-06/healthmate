import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';

/// Pure validation functions (no Flutter imports) so they are trivially
/// unit-testable. Each returns an error message, or `null` when valid.
class Validators {
  Validators._();

  static String? date(DateTime? value, {DateTime? today}) {
    if (value == null) return 'Please select a date';
    final now = AppDateUtils.dateOnly(today ?? DateTime.now());
    if (AppDateUtils.dateOnly(value).isAfter(now)) {
      return 'Date cannot be in the future';
    }
    return null;
  }

  static String? steps(String? value) => _integer(
        value,
        emptyMessage: 'Enter steps',
        max: AppConstants.maxSteps,
        rangeMessage: 'Steps must be between 0 and 100,000',
      );

  static String? calories(String? value) => _integer(
        value,
        emptyMessage: 'Enter calories',
        max: AppConstants.maxCalories,
        rangeMessage: 'Calories must be between 0 and 10,000',
      );

  static String? water(String? value) => _integer(
        value,
        emptyMessage: 'Enter water intake',
        max: AppConstants.maxWater,
        rangeMessage: 'Water must be between 0 and 10,000 ml',
      );

  /// Whole-form rule: at least one value must be above zero.
  static String? atLeastOne(int steps, int calories, int water) =>
      (steps > 0 || calories > 0 || water > 0)
          ? null
          : 'Enter at least one activity value';

  static String? _integer(
    String? value, {
    required String emptyMessage,
    required int max,
    required String rangeMessage,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return emptyMessage;
    final number = int.tryParse(text);
    if (number == null) return 'Enter a valid number';
    if (number < 0 || number > max) return rangeMessage;
    return null;
  }
}
