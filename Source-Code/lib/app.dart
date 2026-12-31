import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/auth_provider.dart';
import 'screens/bookings_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/services_screen.dart';
import 'theme/app_theme.dart';

class ServixaApp extends StatefulWidget {
  const ServixaApp({
    super.key,
    this.authProvider,
    this.bypassAuthForPreview = false,
  });

  final AuthProvider? authProvider;
  final bool bypassAuthForPreview;

  @override
  State<ServixaApp> createState() => _ServixaAppState();
}

class _ServixaAppState extends State<ServixaApp> {
  late final AuthProvider _authProvider;
  late final bool _ownsAuth;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsAuth = widget.authProvider == null;
    _authProvider = widget.authProvider ?? AuthProvider();
    if (!widget.bypassAuthForPreview && !_authProvider.isInitialized) {
      _authProvider.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsAuth) {
      _authProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _authProvider,
      builder: (context, _) {
        Widget home;
        if (widget.bypassAuthForPreview || _authProvider.isAuthenticated) {
          home = _buildShell();
        } else if (!_authProvider.isInitialized) {
          home = const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        } else if (!_authProvider.hasSeenOnboarding) {
          home = OnboardingScreen(
            onFinish: _authProvider.completeOnboarding,
          );
        } else {
          home = LoginScreen(
            authProvider: _authProvider,
            onAuthenticated: () => setState(() => _selectedIndex = 0),
          );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: home,
        );
      },
    );
  }

  Widget _buildShell() {
    const pages = <Widget>[
      HomeScreen(),
      ServicesScreen(),
      BookingsScreen(),
      ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.handyman_outlined),
            selectedIcon: Icon(Icons.handyman),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
