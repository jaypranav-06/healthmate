import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_viewmodel.dart';
import 'features/dashboard/view/dashboard_screen.dart';
import 'features/record_form/view/record_form_screen.dart';
import 'features/records/view/records_list_screen.dart';

class HealthMateApp extends StatelessWidget {
  const HealthMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeViewModel>().mode;
    return MaterialApp(
      title: 'HealthMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      home: const HomeShell(),
    );
  }
}

/// Bottom navigation (Dashboard | Records) plus the (+) add button.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [DashboardScreen(), RecordsListScreen()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add record',
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const RecordFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Records',
          ),
        ],
      ),
    );
  }
}
