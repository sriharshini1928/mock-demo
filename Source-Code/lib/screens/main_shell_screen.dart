import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/request_provider.dart';
import 'bookings_screen.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'request_detail_screen.dart';
import 'request_form_screen.dart';

/// Five-tab main navigation shell: Home, Explore, Create, Activity, Profile.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.authProvider,
    required this.requestProvider,
    required this.notificationProvider,
  });

  final AuthProvider authProvider;
  final RequestProvider requestProvider;
  final NotificationProvider notificationProvider;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    final userId = widget.authProvider.currentUser?.id ?? 'u_maya';
    if (widget.requestProvider.requests.isEmpty && !widget.requestProvider.isLoading) {
      widget.requestProvider.loadAll(userId: userId);
    }
    if (widget.notificationProvider.notifications.isEmpty && !widget.notificationProvider.isLoading) {
      widget.notificationProvider.refresh();
    }
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        authProvider: widget.authProvider,
        requestProvider: widget.requestProvider,
        notificationProvider: widget.notificationProvider,
        onNavigateTab: _selectTab,
      ),
      ExploreScreen(
        requestProvider: widget.requestProvider,
        onOpenRequest: (req) {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => RequestDetailScreen(
                requestId: req.id,
                authProvider: widget.authProvider,
                requestProvider: widget.requestProvider,
              ),
            ),
          );
        },
      ),
      RequestFormScreen(
        authProvider: widget.authProvider,
        requestProvider: widget.requestProvider,
        onSubmitted: (_) => _selectTab(1),
      ),
      const BookingsScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.bolt_outlined),
            selectedIcon: Icon(Icons.bolt),
            label: 'Activity',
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
