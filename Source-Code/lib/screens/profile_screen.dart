import 'package:material_ui/material_ui.dart';

import '../core/constants.dart';
import '../models/app_user.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/request_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import 'about_screen.dart';
import 'edit_profile_screen.dart';
import 'help_screen.dart';
import 'privacy_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.authProvider,
    this.requestProvider,
    this.themeMode = ThemeMode.system,
    this.onThemeModeChanged,
  });

  final AuthProvider? authProvider;
  final RequestProvider? requestProvider;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      ?authProvider,
      ?requestProvider,
    ];

    if (listenables.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(child: Text('Profile & settings')),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge(listenables),
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final user = authProvider?.currentUser ??
            AppUser(
              id: 'u_maya',
              name: 'Maya Rao',
              email: 'maya@servixa.local',
              role: UserRole.member,
              location: 'Indiranagar',
              joinedAt: DateTime(2026, 10, 1),
            );
        final all = requestProvider?.requests ?? const <ServiceRequest>[];
        final createdCount = all.where((r) => r.createdByUserId == user.id).length;
        final joinedCount =
            all.where((r) => requestProvider?.hasJoined(r.id, user.id) ?? false).length;
        final resolvedCount = all
            .where((r) =>
                (r.createdByUserId == user.id || r.assignedToUserId == user.id) &&
                (r.status == RequestStatus.resolved || r.status == RequestStatus.completed))
            .length;
        final reports = requestProvider?.reports ?? const [];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            actions: [
              if (authProvider != null)
                IconButton(
                  tooltip: 'Settings',
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => SettingsScreen(
                          authProvider: authProvider!,
                          themeMode: themeMode,
                          onThemeModeChanged: onThemeModeChanged ?? (_) {},
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.settings_outlined),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: colors.primary.withValues(alpha: 0.14),
                        child: Text(
                          user.name.isNotEmpty ? user.name[0].toUpperCase() : 'S',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: colors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    user.name,
                                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                  ),
                                ),
                                if (user.isVerified) ...[
                                  const SizedBox(width: 6),
                                  const Icon(Icons.verified, size: 16, color: AppColors.success),
                                ],
                              ],
                            ),
                            Text(
                              user.email,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 6),
                            Chip(
                              label: Text(user.role.label),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ),
                      if (authProvider != null)
                        IconButton.filledTonal(
                          tooltip: 'Edit profile',
                          onPressed: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => EditProfileScreen(authProvider: authProvider!),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _ProfileStat(label: 'Posted', value: '$createdCount', color: colors.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStat(label: 'Joined', value: '$joinedCount', color: AppColors.secondary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ProfileStat(label: 'Resolved', value: '$resolvedCount', color: AppColors.success),
                  ),
                ],
              ),
              if (user.location.isNotEmpty || user.phone.isNotEmpty || user.bio.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (user.bio.isNotEmpty) ...[
                          Text(user.bio, style: Theme.of(context).textTheme.bodyMedium),
                          const Divider(height: 18),
                        ],
                        if (user.location.isNotEmpty)
                          Row(
                            children: [
                              const Icon(Icons.location_on_outlined, size: 16),
                              const SizedBox(width: 8),
                              Expanded(child: Text(user.location)),
                            ],
                          ),
                        if (user.phone.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.phone_outlined, size: 16),
                              const SizedBox(width: 8),
                              Expanded(child: Text(user.phone)),
                            ],
                          ),
                        ],
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined, size: 16),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Member since ${DateFormatter.formatDate(user.joinedAt)}')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {themeMode},
                onSelectionChanged: (sel) => onThemeModeChanged?.call(sel.first),
              ),
              const SizedBox(height: 20),
              Text(
                'Account & support',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    if (authProvider != null) ...[
                      ListTile(
                        leading: const Icon(Icons.edit_outlined),
                        title: const Text('Edit profile'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => EditProfileScreen(authProvider: authProvider!),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.tune_outlined),
                        title: const Text('Settings & notifications'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => SettingsScreen(
                              authProvider: authProvider!,
                              themeMode: themeMode,
                              onThemeModeChanged: onThemeModeChanged ?? (_) {},
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const Text('Privacy & data'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute<void>(
                            builder: (_) => PrivacyScreen(authProvider: authProvider!),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                    ],
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('Help & FAQ'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(builder: (_) => const HelpScreen()),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('About ${AppConstants.appName}'),
                      subtitle: const Text('Version ${AppConstants.appVersion}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
                      ),
                    ),
                  ],
                ),
              ),
              if (user.role == UserRole.moderator && reports.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Moderation queue (${reports.length})',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...reports.map(
                  (rep) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: const Icon(Icons.flag_outlined, color: AppColors.warning),
                        title: Text('${rep.reason.label} · ${rep.targetType}'),
                        subtitle: Text(rep.details.isNotEmpty ? rep.details : rep.targetId),
                        trailing: Text(rep.status.label, style: Theme.of(context).textTheme.labelSmall),
                      ),
                    ),
                  ),
                ),
              ],
              if (authProvider != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => authProvider!.logout(),
                  style: OutlinedButton.styleFrom(foregroundColor: colors.error),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
