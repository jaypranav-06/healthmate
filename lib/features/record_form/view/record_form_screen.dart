import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/widgets/metric_input_field.dart';
import '../../../data/models/health_record.dart';
import '../../../data/repositories/health_record_repository.dart';
import '../validators.dart';
import '../viewmodel/record_form_viewmodel.dart';

/// Add / Edit screen. Pass [record] to edit; leave null to add.
class RecordFormScreen extends StatelessWidget {
  const RecordFormScreen({super.key, this.record});

  final HealthRecord? record;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (c) => RecordFormViewModel(
        c.read<HealthRecordRepository>(),
        editingRecord: record,
      ),
      child: _RecordFormBody(record: record),
    );
  }
}

class _RecordFormBody extends StatefulWidget {
  const _RecordFormBody({this.record});

  final HealthRecord? record;

  @override
  State<_RecordFormBody> createState() => _RecordFormBodyState();
}

class _RecordFormBodyState extends State<_RecordFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dateCtrl;
  late final TextEditingController _stepsCtrl;
  late final TextEditingController _caloriesCtrl;
  late final TextEditingController _waterCtrl;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final r = widget.record;
    _date = r?.date ?? AppDateUtils.dateOnly(DateTime.now());
    _dateCtrl = TextEditingController(text: AppDateUtils.displayDate(_date));
    _stepsCtrl = TextEditingController(text: r?.steps.toString() ?? '');
    _caloriesCtrl = TextEditingController(text: r?.calories.toString() ?? '');
    _waterCtrl = TextEditingController(text: r?.water.toString() ?? '');
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _stepsCtrl.dispose();
    _caloriesCtrl.dispose();
    _waterCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = AppDateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2020),
      lastDate: today, // future dates are blocked
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = AppDateUtils.displayDate(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final steps = int.parse(_stepsCtrl.text.trim());
    final calories = int.parse(_caloriesCtrl.text.trim());
    final water = int.parse(_waterCtrl.text.trim());

    final messenger = ScaffoldMessenger.of(context);
    final wholeFormError = Validators.atLeastOne(steps, calories, water);
    if (wholeFormError != null) {
      messenger.showSnackBar(SnackBar(content: Text(wholeFormError)));
      return;
    }

    final vm = context.read<RecordFormViewModel>();
    final navigator = Navigator.of(context);
    final ok = await vm.save(
      HealthRecord(
        id: widget.record?.id,
        date: _date,
        steps: steps,
        calories: calories,
        water: water,
      ),
    );
    if (!mounted) return;
    if (ok) {
      messenger.showSnackBar(const SnackBar(content: Text('Record saved')));
      navigator.pop();
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Something went wrong')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaving = context.select<RecordFormViewModel, bool>((vm) => vm.isSaving);
    final isEditing = widget.record != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edit Record' : 'Add Record')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _dateCtrl,
                  readOnly: true,
                  onTap: _pickDate,
                  validator: (_) => Validators.date(_date),
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 16),
                MetricInputField(
                  controller: _stepsCtrl,
                  label: 'Steps',
                  icon: Icons.directions_walk,
                  suffix: 'steps',
                  color: AppColors.stepsGreen,
                  validator: Validators.steps,
                ),
                const SizedBox(height: 16),
                MetricInputField(
                  controller: _caloriesCtrl,
                  label: 'Calories burned',
                  icon: Icons.local_fire_department,
                  suffix: 'kcal',
                  color: AppColors.caloriesRed,
                  validator: Validators.calories,
                ),
                const SizedBox(height: 16),
                MetricInputField(
                  controller: _waterCtrl,
                  label: 'Water intake',
                  icon: Icons.water_drop,
                  suffix: 'ml',
                  color: AppColors.waterBlue,
                  validator: Validators.water,
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: isSaving ? null : _save,
                    icon: isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(isSaving ? 'Saving...' : 'Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
