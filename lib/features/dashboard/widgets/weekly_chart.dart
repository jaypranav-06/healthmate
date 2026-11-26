import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/daily_totals.dart';

enum ChartMetric { steps, calories, water }

/// Bar chart of the last 7 days with a metric switcher and simple statistics
/// (weekly average and best day).
class WeeklyChart extends StatefulWidget {
  const WeeklyChart({super.key, required this.days});

  final List<DailyTotals> days;

  @override
  State<WeeklyChart> createState() => _WeeklyChartState();
}

class _WeeklyChartState extends State<WeeklyChart> {
  ChartMetric _metric = ChartMetric.steps;

  int _value(DailyTotals d) => switch (_metric) {
        ChartMetric.steps => d.steps,
        ChartMetric.calories => d.calories,
        ChartMetric.water => d.water,
      };

  Color get _color => switch (_metric) {
        ChartMetric.steps => AppColors.stepsGreen,
        ChartMetric.calories => AppColors.caloriesRed,
        ChartMetric.water => AppColors.waterBlue,
      };

  String get _unit => switch (_metric) {
        ChartMetric.steps => 'steps',
        ChartMetric.calories => 'kcal',
        ChartMetric.water => 'ml',
      };

  @override
  Widget build(BuildContext context) {
    final days = widget.days;
    if (days.isEmpty) return const SizedBox.shrink();

    final nf = NumberFormat.decimalPattern();
    final values = days.map(_value).toList();
    final total = values.fold<int>(0, (a, b) => a + b);
    final average = (total / days.length).round();
    final bestIndex = values.indexOf(values.reduce((a, b) => a > b ? a : b));
    final maxY = (values.reduce((a, b) => a > b ? a : b) * 1.2).clamp(10, double.infinity).toDouble();

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(90),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last 7 days', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<ChartMetric>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ChartMetric.steps, label: Text('Steps')),
                ButtonSegment(value: ChartMetric.calories, label: Text('Calories')),
                ButtonSegment(value: ChartMetric.water, label: Text('Water')),
              ],
              selected: {_metric},
              onSelectionChanged: (s) => setState(() => _metric = s.first),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i < 0 || i >= days.length) return const SizedBox.shrink();
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(
                              AppDateUtils.weekday(days[i].date),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < days.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: values[i].toDouble(),
                            color: _color,
                            width: 18,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text('Daily average: ${nf.format(average)} $_unit'),
            if (values[bestIndex] > 0)
              Text(
                'Best day: ${AppDateUtils.weekday(days[bestIndex].date)} '
                '(${nf.format(values[bestIndex])} $_unit)',
              ),
          ],
        ),
      ),
    );
  }
}
