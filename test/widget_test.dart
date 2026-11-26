import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:healthmate/data/database/database_helper.dart';
import 'package:healthmate/data/repositories/health_record_repository.dart';
import 'package:healthmate/features/record_form/view/record_form_screen.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('saving an empty form shows validation errors', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    // The repository is never reached: validation fails first.
    final repo = HealthRecordRepository(DatabaseHelper.instance);

    await tester.pumpWidget(
      Provider<HealthRecordRepository>.value(
        value: repo,
        child: const MaterialApp(home: RecordFormScreen()),
      ),
    );

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Enter steps'), findsOneWidget);
    expect(find.text('Enter calories'), findsOneWidget);
    expect(find.text('Enter water intake'), findsOneWidget);
  });

  testWidgets('form title reflects add mode', (tester) async {
    final repo = HealthRecordRepository(DatabaseHelper.instance);
    await tester.pumpWidget(
      Provider<HealthRecordRepository>.value(
        value: repo,
        child: const MaterialApp(home: RecordFormScreen()),
      ),
    );
    expect(find.text('Add Record'), findsOneWidget);
  });
}
