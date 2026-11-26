import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_utils.dart';

/// Shows the active date filter as a chip with a "clear" (x) button.
class DateFilterBar extends StatelessWidget {
  const DateFilterBar({
    super.key,
    required this.date,
    required this.onClear,
  });

  final DateTime date;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: InputChip(
          avatar: const Icon(Icons.filter_alt, size: 18),
          label: Text('Date: ${AppDateUtils.displayDate(date)}'),
          onDeleted: onClear,
          deleteButtonTooltipMessage: 'Clear filter',
        ),
      ),
    );
  }
}
