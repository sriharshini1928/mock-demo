import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'core/roof_materials.dart';
import 'models/rainwater_calculation.dart';
import 'providers/rainwater_controller.dart';
import 'routes/app_routes.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({
    super.key,
    this.controller,
  });

  final RainwaterController? controller;

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  late final RainwaterController _controller;
  late final bool _ownsController;
  final GlobalKey<CalculatorScreenState> _calculatorKey = GlobalKey<CalculatorScreenState>();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? RainwaterController();
    if (!_controller.isLoaded) {
      _controller.load();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _openTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _applyPreset(PropertyPreset preset) {
    _openTab(1);
    _calculatorKey.currentState?.loadPreset(preset);
  }

  void _editCalculation(RainwaterCalculation calculation) {
    _openTab(1);
    _calculatorKey.currentState?.loadCalculation(calculation);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appTitle,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.settings.themePreference.themeMode,
          home: Builder(
            builder: (innerContext) {
              final destinations = <Widget>[
                DashboardScreen(
                  controller: _controller,
                  onStartCalculation: () => _openTab(1),
                  onApplyPreset: _applyPreset,
                  onOpenHistory: () => _openTab(2),
                  onOpenGuide: () => _openTab(3),
                  onOpenSettings: () => AppRoutes.openSettings(innerContext, _controller),
                ),
                CalculatorScreen(
                  key: _calculatorKey,
                  controller: _controller,
                  onSaved: () => _openTab(2),
                ),
                HistoryScreen(
                  controller: _controller,
                  onStartNew: () => _openTab(1),
                  onEditCalculation: _editCalculation,
                ),
                GuideScreen(controller: _controller),
              ];

              return Scaffold(
                body: IndexedStack(index: _selectedIndex, children: destinations),
                bottomNavigationBar: NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _openTab,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.calculate_outlined),
                      selectedIcon: Icon(Icons.calculate),
                      label: 'Calculate',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history_outlined),
                      selectedIcon: Icon(Icons.history),
                      label: 'History',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.menu_book_outlined),
                      selectedIcon: Icon(Icons.menu_book),
                      label: 'Guide',
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
