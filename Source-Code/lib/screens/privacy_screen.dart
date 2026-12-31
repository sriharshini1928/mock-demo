import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auth_provider.dart';
import '../theme/app_colors.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({
    super.key,
    required this.authProvider,
  });

  final AuthProvider authProvider;

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _maskContactInfo = true;
  bool _hideLocationPreview = false;

  Future<void> _exportLocalSummary() async {
    final user = widget.authProvider.currentUser;
    final text = 'Servixa Account Export\n'
        'Name: ${user?.name ?? 'N/A'}\n'
        'Email: ${user?.email ?? 'N/A'}\n'
        'Role: ${user?.role.label ?? 'N/A'}\n'
        'Location: ${user?.location ?? 'N/A'}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Account summary copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Privacy & data')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.shield_outlined, color: AppColors.success),
              title: const Text('Offline-first privacy', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(
                'Servixa stores all data locally on this device. Passwords use salted SHA-256 hashing and are never sent to external servers.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Visibility controls',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Mask phone & email'),
                  subtitle: const Text('Only reveal contact info after participation is accepted'),
                  value: _maskContactInfo,
                  onChanged: (v) => setState(() => _maskContactInfo = v),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Hide exact unit on previews'),
                  subtitle: const Text('Show neighbourhood name only in Explore cards'),
                  value: _hideLocationPreview,
                  onChanged: (v) => setState(() => _hideLocationPreview = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Your data',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.download_outlined),
                  title: const Text('Export account summary'),
                  subtitle: const Text('Copy local profile metadata to clipboard'),
                  onTap: _exportLocalSummary,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: const Text('Security architecture'),
                  subtitle: const Text('Salted SHA-256 + constant-time verification'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
