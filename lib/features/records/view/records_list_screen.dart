import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/health_record.dart';
import '../../record_form/view/record_form_screen.dart';
import '../viewmodel/records_viewmodel.dart';
import '../widgets/date_filter_bar.dart';
import '../widgets/record_tile.dart';

class RecordsListScreen extends StatelessWidget {
  const RecordsListScreen({super.key});

  Future<void> _pickFilterDate(BuildContext context) async {
    final vm = context.read<RecordsViewModel>();
    final today = AppDateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: vm.selectedDate ?? today,
      firstDate: DateTime(2020),
      lastDate: today,
      helpText: 'Search records by date',
    );
    if (picked != null) vm.filterByDate(picked);
  }

  void _openEdit(BuildContext context, HealthRecord record) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecordFormScreen(record: record)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecordsViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Records'),
        actions: [
          IconButton(
            tooltip: 'Search by date',
            icon: const Icon(Icons.calendar_month),
            onPressed: () => _pickFilterDate(context),
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.selectedDate != null)
            DateFilterBar(date: vm.selectedDate!, onClear: vm.clearFilter),
          Expanded(child: _buildBody(context, vm)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, RecordsViewModel vm) {
    if (vm.isLoading && vm.records.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (vm.errorMessage != null && vm.records.isEmpty) {
      return EmptyState(
        icon: Icons.error_outline,
        message: vm.errorMessage!,
        actionLabel: 'Retry',
        onAction: vm.load,
      );
    }
    if (vm.records.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        message: vm.isFiltered
            ? 'No records found for this date'
            : 'No records yet. Tap + to add one.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88), // room for the FAB
      itemCount: vm.records.length,
      itemBuilder: (context, index) {
        final record = vm.records[index];
        return Dismissible(
          key: ValueKey(record.id),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 24),
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.error,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.delete,
                color: Theme.of(context).colorScheme.onError),
          ),
          confirmDismiss: (_) => showConfirmDialog(
            context,
            title: 'Delete record?',
            message: 'Delete the entry for '
                '${AppDateUtils.displayDate(record.date)}?',
          ),
          onDismissed: (_) {
            final messenger = ScaffoldMessenger.of(context);
            vm.deleteRecord(record);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: const Text('Record deleted'),
                  action: SnackBarAction(label: 'Undo', onPressed: vm.undoDelete),
                ),
              );
          },
          child: RecordTile(record: record, onTap: () => _openEdit(context, record)),
        );
      },
    );
  }
}
