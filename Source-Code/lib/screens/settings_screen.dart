import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.authProvider,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final AuthProvider authProvider;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ThemeMode _selectedTheme;
  bool _statusAlerts = true;
  bool _commentAlerts = true;
  bool _participationAlerts = true;
  bool _remindersEnabled = true;

  @override
  void initState() {
    super.initState();
    _selectedTheme = widget.themeMode;
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Your offline requests and history remain safely stored on this device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.authProvider.logout();
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text('System'),
                  icon: Icon(Icons.brightness_auto_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text('Light'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text('Dark'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: {_selectedTheme},
              onSelectionChanged: (selection) {
                final next = selection.first;
                setState(() => _selectedTheme = next);
                widget.onThemeModeChanged(next);
              },
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Notification controls',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Status updates'),
                  subtitle: const Text('Notify when requests move between states'),
                  value: _statusAlerts,
                  onChanged: (v) => setState(() => _statusAlerts = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Community comments'),
                  subtitle: const Text('Alert on replies in followed requests'),
                  value: _commentAlerts,
                  onChanged: (v) => setState(() => _commentAlerts = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Volunteer joins & withdrawals'),
                  subtitle: const Text('Track participation changes on your posts'),
                  value: _participationAlerts,
                  onChanged: (v) => setState(() => _participationAlerts = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Target date reminders'),
                  subtitle: const Text('Remind before upcoming scheduled tasks'),
                  value: _remindersEnabled,
                  onChanged: (v) => setState(() => _remindersEnabled = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Account management',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_circle_outlined),
                  title: Text(widget.authProvider.currentUser?.name ?? 'Local account'),
                  subtitle: Text(widget.authProvider.currentUser?.email ?? 'Offline session'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.logout, color: Theme.of(context).colorScheme.error),
                  title: const Text('Sign out'),
                  subtitle: const Text('Return to the sign-in screen'),
                  onTap: _confirmSignOut,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
