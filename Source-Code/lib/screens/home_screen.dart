import 'package:material_ui/material_ui.dart';

import '../models/service_category.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/request_provider.dart';
import '../theme/app_colors.dart';
import 'notification_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.authProvider,
    this.requestProvider,
    this.notificationProvider,
    this.onNavigateTab,
    this.onOpenRequest,
  });

  final AuthProvider? authProvider;
  final RequestProvider? requestProvider;
  final NotificationProvider? notificationProvider;
  final ValueChanged<int>? onNavigateTab;
  final ValueChanged<ServiceRequest>? onOpenRequest;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _selectedNeighborhood = 'All areas';
  ServiceCategory? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _refresh() async {
    final userId = widget.authProvider?.currentUser?.id ?? 'u_maya';
    await Future.wait([
      widget.requestProvider?.loadAll(userId: userId) ?? Future<void>.value(),
      widget.notificationProvider?.refresh() ?? Future<void>.value(),
    ]);
  }

  void _openNotificationsSheet() {
    final auth = widget.authProvider;
    final req = widget.requestProvider;
    final note = widget.notificationProvider;
    if (auth == null || req == null || note == null) return;

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => NotificationScreen(
          authProvider: auth,
          requestProvider: req,
          notificationProvider: note,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listenables = <Listenable>[
      ?widget.authProvider,
      ?widget.requestProvider,
      ?widget.notificationProvider,
    ];

    if (listenables.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Servixa')),
        body: const Center(child: Text('Servixa Home')),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge(listenables),
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final userName = widget.authProvider?.currentUser?.name.split(' ').first ?? 'Neighbor';
        final allRequests = widget.requestProvider?.requests ?? const <ServiceRequest>[];
        final unreadCount = widget.notificationProvider?.unreadCount ?? 0;

        final neighborhoods = <String>{
          'All areas',
          ...allRequests.map((r) => r.location.trim()).where((s) => s.isNotEmpty),
        }.toList();

        final query = _searchController.text.trim().toLowerCase();
        final filtered = allRequests.where((r) {
          final matchesArea =
              _selectedNeighborhood == 'All areas' || r.location == _selectedNeighborhood;
          final matchesCat = _selectedCategory == null || r.category == _selectedCategory;
          final matchesQuery = query.isEmpty ||
              r.title.toLowerCase().contains(query) ||
              r.description.toLowerCase().contains(query) ||
              r.category.label.toLowerCase().contains(query);
          return matchesArea && matchesCat && matchesQuery;
        }).toList();

        final openCount =
            filtered.where((r) => r.status == RequestStatus.open || r.status == RequestStatus.assigned).length;
        final inProgressCount =
            filtered.where((r) => r.status == RequestStatus.inProgress).length;
        final resolvedCount =
            filtered.where((r) => r.status == RequestStatus.resolved || r.status == RequestStatus.completed).length;

        final urgent = filtered
            .where((r) =>
                !r.status.isTerminal &&
                (r.priority == RequestPriority.urgent || r.priority == RequestPriority.high))
            .toList();

        return Scaffold(
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.handyman_rounded, color: Colors.white, size: 22),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Servixa',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Text(
                              '${_greeting()}, $userName',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Notifications',
                        onPressed: _openNotificationsSheet,
                        icon: Badge(
                          isLabelVisible: unreadCount > 0,
                          label: Text('$unreadCount'),
                          child: const Icon(Icons.notifications_outlined),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final searchField = TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search requests, services...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.clear),
                                )
                              : null,
                        ),
                      );
                      final areaPicker = Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: colors.outlineVariant),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: neighborhoods.contains(_selectedNeighborhood)
                                ? _selectedNeighborhood
                                : 'All areas',
                            icon: const Icon(Icons.location_on_outlined, size: 18),
                            items: neighborhoods
                                .map(
                                  (area) => DropdownMenuItem(
                                    value: area,
                                    child: Text(area, overflow: TextOverflow.ellipsis),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _selectedNeighborhood = value);
                            },
                          ),
                        ),
                      );
                      if (constraints.maxWidth < 400) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            searchField,
                            const SizedBox(height: 10),
                            areaPicker,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: searchField),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 165,
                            child: areaPicker,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _StatusCountCard(
                          label: 'Open',
                          count: openCount,
                          color: colors.primary,
                          icon: Icons.radio_button_checked,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatusCountCard(
                          label: 'In Progress',
                          count: inProgressCount,
                          color: AppColors.warning,
                          icon: Icons.autorenew,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatusCountCard(
                          label: 'Resolved',
                          count: resolvedCount,
                          color: AppColors.success,
                          icon: Icons.check_circle_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Quick actions',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: () => widget.onNavigateTab?.call(2),
                        icon: const Icon(Icons.add),
                        label: const Text('New request'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigateTab?.call(1),
                        icon: const Icon(Icons.explore_outlined),
                        label: const Text('Explore'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigateTab?.call(3),
                        icon: const Icon(Icons.bolt_outlined),
                        label: const Text('Activity'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => widget.onNavigateTab?.call(4),
                        icon: const Icon(Icons.person_outline),
                        label: const Text('Profile'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Categories',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All'),
                            selected: _selectedCategory == null,
                            onSelected: (_) => setState(() => _selectedCategory = null),
                          ),
                        ),
                        ...ServiceCategory.values.map(
                          (cat) => Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(cat.label),
                              selected: _selectedCategory == cat,
                              onSelected: (_) => setState(
                                () => _selectedCategory = _selectedCategory == cat ? null : cat,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Urgent highlights',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  if (urgent.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          'No urgent or high-priority requests matching your filters.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ),
                    )
                  else
                    ...urgent.map(
                      (req) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Card(
                          child: ListTile(
                            onTap: () => widget.onOpenRequest?.call(req),
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: (req.priority == RequestPriority.urgent
                                        ? AppColors.error
                                        : AppColors.warning)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.priority_high_rounded,
                                color: req.priority == RequestPriority.urgent
                                    ? AppColors.error
                                    : AppColors.warning,
                              ),
                            ),
                            title: Text(req.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text('${req.category.label} · ${req.location}'),
                            trailing: Text(req.status.label, style: Theme.of(context).textTheme.labelSmall),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusCountCard extends StatelessWidget {
  const _StatusCountCard({
    required this.label,
    required this.count,
    required this.color,
    required this.icon,
  });

  final String label;
  final int count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        ),
      ),
    );
  }
}
