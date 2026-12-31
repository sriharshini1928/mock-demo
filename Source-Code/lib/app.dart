import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'screens/bookings_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/services_screen.dart';
import 'theme/app_theme.dart';

class ServixaApp extends StatefulWidget {
  const ServixaApp({super.key});

  @override
  State<ServixaApp> createState() => _ServixaAppState();
}

class _ServixaAppState extends State<ServixaApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      HomeScreen(),
      ServicesScreen(),
      BookingsScreen(),
      ProfileScreen(),
    ];

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.handyman_outlined), selectedIcon: Icon(Icons.handyman), label: 'Services'),
            NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: 'Bookings'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
