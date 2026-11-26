import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/theme_viewmodel.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/empty_state.dart';
import '../../record_form/view/record_form_screen.dart';
import '../viewmodel/dashboard_viewmodel.dart';
import '../widgets/today_summary.dart';
import '../widgets/weekly_chart.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openAdd(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RecordFormScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('HealthMate'),
            Text(
              'Today - ${AppDateUtils.displayDate(DateTime.now())}',
              style: text.bodyMedium,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Toggle dark mode',
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context
                .read<ThemeViewModel>()
                .toggle(Theme.of(context).brightness),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: vm.refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            if (vm.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  vm.errorMessage!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            if (vm.isLoading && vm.weekly.isEmpty)
              const Padding(
                padding: EdgeInsets.all(48),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (!vm.today.hasData)
              SizedBox(
                height: 320,
                child: EmptyState(
                  icon: Icons.self_improvement,
                  message: 'No activity logged today',
                  actionLabel: 'Add entry',
                  onAction: () => _openAdd(context),
                ),
              )
            else ...[
              TodaySummary(totals: vm.today),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: ActionChip(
                  avatar: const Icon(Icons.water_drop, color: AppColors.waterBlue),
                  label: const Text('+${AppConstants.quickWaterMl} ml water'),
                  onPressed: () => vm.addWater(AppConstants.quickWaterMl),
                ),
              ),
            ],
            if (vm.weekly.isNotEmpty) ...[
              const SizedBox(height: 16),
              WeeklyChart(days: vm.weekly),
            ],
          ],
        ),
      ),
    );
  }
}
