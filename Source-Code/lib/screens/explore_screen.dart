import 'package:material_ui/material_ui.dart';

import '../models/service_category.dart';
import '../models/service_request.dart';
import '../providers/request_provider.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';

enum ExploreSort {
  newest('Newest'),
  recentlyUpdated('Recently updated'),
  priority('Priority');

  const ExploreSort(this.label);
  final String label;
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.requestProvider,
    this.onOpenRequest,
  });

  final RequestProvider requestProvider;
  final ValueChanged<ServiceRequest>? onOpenRequest;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const int _pageSize = 6;

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  ServiceCategory? _categoryFilter;
  String? _neighborhoodFilter;
  RequestPriority? _priorityFilter;
  RequestStatus? _statusFilter;
  bool _urgentOnly = false;
  ExploreSort _sort = ExploreSort.newest;
  int _visibleCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 120) {
      final total = _filterAndSort(widget.requestProvider.requests).length;
      if (_visibleCount < total) {
        setState(() => _visibleCount = (_visibleCount + _pageSize).clamp(0, total));
      }
    }
  }

  int get _activeFilterCount {
    var count = 0;
    if (_categoryFilter != null) count++;
    if (_neighborhoodFilter != null) count++;
    if (_priorityFilter != null) count++;
    if (_statusFilter != null) count++;
    if (_urgentOnly) count++;
    return count;
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _categoryFilter = null;
      _neighborhoodFilter = null;
      _priorityFilter = null;
      _statusFilter = null;
      _urgentOnly = false;
      _visibleCount = _pageSize;
    });
  }

  int _priorityRank(RequestPriority priority) => switch (priority) {
        RequestPriority.urgent => 0,
        RequestPriority.high => 1,
        RequestPriority.medium => 2,
        RequestPriority.low => 3,
      };

  List<ServiceRequest> _filterAndSort(List<ServiceRequest> source) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = source.where((req) {
      if (_categoryFilter != null && req.category != _categoryFilter) return false;
      if (_neighborhoodFilter != null && req.location != _neighborhoodFilter) return false;
      if (_priorityFilter != null && req.priority != _priorityFilter) return false;
      if (_statusFilter != null && req.status != _statusFilter) return false;
      if (_urgentOnly && req.priority != RequestPriority.urgent) return false;
      if (query.isEmpty) return true;

      final matchesTitle = req.title.toLowerCase().contains(query);
      final matchesDesc = req.description.toLowerCase().contains(query);
      final matchesCat = req.category.label.toLowerCase().contains(query);
      final matchesLoc = req.location.toLowerCase().contains(query);
      final matchesTags = req.tags.any((t) => t.toLowerCase().contains(query));
      return matchesTitle || matchesDesc || matchesCat || matchesLoc || matchesTags;
    }).toList();

    switch (_sort) {
      case ExploreSort.newest:
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case ExploreSort.recentlyUpdated:
        filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case ExploreSort.priority:
        filtered.sort((a, b) {
          final rank = _priorityRank(a.priority).compareTo(_priorityRank(b.priority));
          return rank != 0 ? rank : b.updatedAt.compareTo(a.updatedAt);
        });
    }
    return filtered;
  }

  Future<void> _openFilterSheet(List<String> neighborhoods) async {
    var tempCategory = _categoryFilter;
    var tempNeighborhood = _neighborhoodFilter;
    var tempPriority = _priorityFilter;
    var tempStatus = _statusFilter;
    var tempUrgent = _urgentOnly;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Filter requests',
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempCategory = null;
                            tempNeighborhood = null;
                            tempPriority = null;
                            tempStatus = null;
                            tempUrgent = false;
                          });
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<ServiceCategory?>(
                    initialValue: tempCategory,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All categories')),
                      ...ServiceCategory.values.map(
                        (cat) => DropdownMenuItem(value: cat, child: Text(cat.label)),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => tempCategory = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String?>(
                    initialValue: tempNeighborhood,
                    decoration: const InputDecoration(labelText: 'Neighbourhood'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('All areas')),
                      ...neighborhoods.map(
                        (area) => DropdownMenuItem(value: area, child: Text(area)),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => tempNeighborhood = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<RequestPriority?>(
                    initialValue: tempPriority,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any priority')),
                      ...RequestPriority.values.map(
                        (p) => DropdownMenuItem(value: p, child: Text(p.label)),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => tempPriority = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<RequestStatus?>(
                    initialValue: tempStatus,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Any status')),
                      ...RequestStatus.values.map(
                        (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                      ),
                    ],
                    onChanged: (v) => setSheetState(() => tempStatus = v),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Urgent-only'),
                    subtitle: const Text('Show only requests marked Urgent'),
                    value: tempUrgent,
                    onChanged: (v) => setSheetState(() => tempUrgent = v),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _categoryFilter = tempCategory;
                        _neighborhoodFilter = tempNeighborhood;
                        _priorityFilter = tempPriority;
                        _statusFilter = tempStatus;
                        _urgentOnly = tempUrgent;
                        _visibleCount = _pageSize;
                      });
                      Navigator.of(context).pop();
                    },
                    child: const Text('Apply filters'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.requestProvider,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final all = widget.requestProvider.requests;
        final neighborhoods = all
            .map((r) => r.location.trim())
            .where((loc) => loc.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

        final results = _filterAndSort(all);
        final pageItems = results.take(_visibleCount).toList();
        final hasMore = pageItems.length < results.length;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Explore'),
            actions: [
              PopupMenuButton<ExploreSort>(
                tooltip: 'Sort requests',
                initialValue: _sort,
                onSelected: (value) => setState(() {
                  _sort = value;
                  _visibleCount = _pageSize;
                }),
                itemBuilder: (_) => ExploreSort.values
                    .map((s) => PopupMenuItem(value: s, child: Text(s.label)))
                    .toList(),
                icon: const Icon(Icons.sort),
              ),
              IconButton(
                tooltip: 'Filter requests',
                onPressed: () => _openFilterSheet(neighborhoods),
                icon: Badge(
                  isLabelVisible: _activeFilterCount > 0,
                  label: Text('$_activeFilterCount'),
                  child: const Icon(Icons.tune),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() => _visibleCount = _pageSize),
                  decoration: InputDecoration(
                    hintText: 'Search title, description, category, location, tags',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _visibleCount = _pageSize);
                            },
                            icon: const Icon(Icons.clear),
                          )
                        : null,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: Row(
                  children: [
                    Text(
                      '${results.length} request${results.length == 1 ? '' : 's'} · ${_sort.label}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const Spacer(),
                    if (_activeFilterCount > 0 || _searchController.text.isNotEmpty)
                      TextButton(
                        onPressed: _clearAllFilters,
                        child: const Text('Clear all'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: pageItems.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_off_rounded, size: 48, color: colors.outline),
                              const SizedBox(height: 12),
                              Text(
                                'No matching requests found',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Try adjusting your keywords or clearing the active filters.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 16),
                              OutlinedButton.icon(
                                onPressed: _clearAllFilters,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Clear filters'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                        itemCount: pageItems.length + (hasMore ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index >= pageItems.length) {
                            return Center(
                              child: OutlinedButton(
                                onPressed: () => setState(() => _visibleCount += _pageSize),
                                child: Text('Load more (${results.length - pageItems.length} left)'),
                              ),
                            );
                          }
                          final req = pageItems[index];
                          final statusColor = switch (req.status) {
                            RequestStatus.resolved || RequestStatus.completed => AppColors.success,
                            RequestStatus.inProgress => AppColors.warning,
                            RequestStatus.cancelled => AppColors.error,
                            _ => AppColors.primary,
                          };
                          return Card(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () => widget.onOpenRequest?.call(req),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            req.title,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.14),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            req.status.label,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: statusColor,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      req.description,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        Chip(
                                          label: Text(req.category.label),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        Chip(
                                          label: Text(req.priority.label),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                        Chip(
                                          avatar: const Icon(Icons.location_on_outlined, size: 14),
                                          label: Text(req.location),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Updated ${DateFormatter.formatRelative(req.updatedAt)}',
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
