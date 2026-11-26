import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/theme/theme_viewmodel.dart';
import 'data/database/database_helper.dart';
import 'data/repositories/health_record_repository.dart';
import 'features/dashboard/viewmodel/dashboard_viewmodel.dart';
import 'features/records/viewmodel/records_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        // Data layer: one repository shared by every ViewModel.
        Provider<HealthRecordRepository>(
          create: (_) => HealthRecordRepository(DatabaseHelper.instance),
          dispose: (_, repo) => repo.dispose(),
        ),
        // Presentation layer: ViewModels that screens watch.
        ChangeNotifierProvider<ThemeViewModel>(create: (_) => ThemeViewModel()),
        ChangeNotifierProvider<DashboardViewModel>(
          create: (c) => DashboardViewModel(c.read<HealthRecordRepository>()),
        ),
        ChangeNotifierProvider<RecordsViewModel>(
          create: (c) => RecordsViewModel(c.read<HealthRecordRepository>()),
        ),
      ],
      child: const HealthMateApp(),
    ),
  );
}
