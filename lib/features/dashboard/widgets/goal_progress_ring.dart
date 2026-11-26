import 'package:material_ui/material_ui.dart';

/// Circular progress toward a daily goal, with the percentage in the middle.
class GoalProgressRing extends StatelessWidget {
  const GoalProgressRing({
    super.key,
    required this.value,
    required this.goal,
    required this.color,
  });

  final int value;
  final int goal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = goal == 0 ? 0.0 : (value / goal).clamp(0.0, 1.0);
    return Semantics(
      label: '${(progress * 100).round()} percent of daily goal',
      child: SizedBox(
        width: 56,
        height: 56,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox.expand(
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 6,
                color: color,
                backgroundColor: color.withAlpha(50),
              ),
            ),
            Text(
              '${(progress * 100).round()}%',
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}
