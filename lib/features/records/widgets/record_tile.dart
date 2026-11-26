import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/health_record.dart';

/// One row of the records list: date + the three coloured metrics.
class RecordTile extends StatelessWidget {
  const RecordTile({super.key, required this.record, required this.onTap});

  final HealthRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat.decimalPattern();
    // Full width: inside a Dismissible the card would otherwise shrink to its
    // content and the list would look ragged.
    return SizedBox(
        width: double.infinity,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppDateUtils.tileDate(record.date),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      _metric(Icons.directions_walk, AppColors.stepsGreen,
                          '${nf.format(record.steps)} steps'),
                      _metric(
                          Icons.local_fire_department,
                          AppColors.caloriesRed,
                          '${nf.format(record.calories)} kcal'),
                      _metric(Icons.water_drop, AppColors.waterBlue,
                          '${nf.format(record.water)} ml'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  Widget _metric(IconData icon, Color color, String text) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 4),
          Text(text),
        ],
      );
}
