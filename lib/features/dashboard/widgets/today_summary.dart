import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/stat_card.dart';
import '../../../data/models/daily_totals.dart';
import 'goal_progress_ring.dart';

/// The three coloured stat cards for today's totals, each with goal progress.
class TodaySummary extends StatelessWidget {
  const TodaySummary({super.key, required this.totals});

  final DailyTotals totals;

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat.decimalPattern();
    return Column(
      children: [
        StatCard(
          icon: Icons.directions_walk,
          label: 'Steps',
          value: nf.format(totals.steps),
          unit: 'steps',
          color: AppColors.stepsGreen,
          subtitle: 'Goal ${nf.format(AppConstants.dailyStepsGoal)}',
          trailing: GoalProgressRing(
            value: totals.steps,
            goal: AppConstants.dailyStepsGoal,
            color: AppColors.stepsGreen,
          ),
        ),
        const SizedBox(height: 12),
        StatCard(
          icon: Icons.local_fire_department,
          label: 'Calories burned',
          value: nf.format(totals.calories),
          unit: 'kcal',
          color: AppColors.caloriesRed,
          subtitle: 'Goal ${nf.format(AppConstants.dailyCaloriesGoal)}',
          trailing: GoalProgressRing(
            value: totals.calories,
            goal: AppConstants.dailyCaloriesGoal,
            color: AppColors.caloriesRed,
          ),
        ),
        const SizedBox(height: 12),
        StatCard(
          icon: Icons.water_drop,
          label: 'Water intake',
          value: nf.format(totals.water),
          unit: 'ml',
          color: AppColors.waterBlue,
          subtitle: 'Goal ${nf.format(AppConstants.dailyWaterGoal)}',
          trailing: GoalProgressRing(
            value: totals.water,
            goal: AppConstants.dailyWaterGoal,
            color: AppColors.waterBlue,
          ),
        ),
      ],
    );
  }
}
