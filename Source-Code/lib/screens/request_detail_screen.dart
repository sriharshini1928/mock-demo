import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/content_report.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/request_provider.dart';
import '../services/share_service.dart';
import '../theme/app_colors.dart';
import '../utils/date_formatter.dart';
import '../utils/status_transition.dart';
import 'request_form_screen.dart';

class RequestDetailScreen extends StatefulWidget {
  const RequestDetailScreen({
    super.key,
    required this.requestId,
    required this.authProvider,
    required this.requestProvider,
    this.shareService = const ShareService(),
  });

  final String requestId;
  final AuthProvider authProvider;
  final RequestProvider requestProvider;
  final ShareService shareService;

  @override
  State<RequestDetailScreen> createState() => _RequestDetailScreenState();
}

class _RequestDetailScreenState extends State<RequestDetailScreen> {
  bool _busy = false;

  AppUser get _actor =>
      widget.authProvider.currentUser ??
      AppUser(
        id: 'u_maya',
        name: 'Maya Rao',
        email: 'maya@servixa.local',
        role: UserRole.member,
        joinedAt: DateTime.now(),
      );

  ServiceRequest? _findRequest() {
    for (final r in widget.requestProvider.requests) {
      if (r.id == widget.requestId) return r;
    }
    return null;
  }

  Future<void> _handleJoin(ServiceRequest request) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await widget.requestProvider.joinRequest(
      requestId: request.id,
      actor: _actor,
      note: 'Joined from request details',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'You joined "${request.title}".'
              : (widget.requestProvider.errorMessage ?? 'Could not join request.'),
        ),
      ),
    );
  }

  Future<void> _handleWithdraw(ServiceRequest request) async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await widget.requestProvider.withdrawFromRequest(
      requestId: request.id,
      actor: _actor,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Withdrew from "${request.title}".'
              : (widget.requestProvider.errorMessage ?? 'Could not withdraw.'),
        ),
      ),
    );
  }

  Future<void> _handleShare(ServiceRequest request) async {
    await widget.shareService.shareRequest(request);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Request summary copied to clipboard for sharing.')),
    );
  }

  void _showContactDialog(ServiceRequest request) {
    final prefTag = request.tags.firstWhere(
      (t) => t.startsWith('contact:'),
      orElse: () => 'contact:inApp',
    );
    final channel = prefTag.replaceFirst('contact:', '');
    final label = switch (channel) {
      'phone' => 'Phone (masked until accepted)',
      'email' => 'Email (masked until accepted)',
      _ => 'In-app comment thread',
    };

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact requester'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'For privacy, direct phone numbers and emails are hidden until participation is confirmed.',
            ),
            const SizedBox(height: 12),
            Text(
              'Preferred channel: $label',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Area: ${request.location}'),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReportDialog(ServiceRequest request) async {
    var selectedReason = ReportReason.misleading;
    final detailsController = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Report request'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<ReportReason>(
                initialValue: selectedReason,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: ReportReason.values
                    .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedReason = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Details (optional)',
                  hintText: 'Explain why this needs moderator review',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Submit report'),
            ),
          ],
        ),
      ),
    );

    if (submitted != true) {
      detailsController.dispose();
      return;
    }

    final ok = await widget.requestProvider.submitReport(
      targetId: request.id,
      targetType: 'request',
      reporter: _actor,
      reason: selectedReason,
      details: detailsController.text,
    );
    detailsController.dispose();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Report submitted for moderator review.'
              : (widget.requestProvider.errorMessage ?? 'Could not submit report.'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.requestProvider,
      builder: (context, _) {
        final request = _findRequest();
        if (request == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Request details')),
            body: const Center(child: Text('Request not found.')),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final participants = widget.requestProvider.activeParticipantsFor(request.id);
        final isCreator = _actor.id == request.createdByUserId;
        final hasJoined = widget.requestProvider.hasJoined(request.id, _actor.id);
        final isFollowing = widget.requestProvider.isFollowing(request.id);
        final joinDecision = StatusTransition.evaluateJoin(
          request: request,
          actor: _actor,
          activeParticipantCount: participants.length,
          alreadyJoined: hasJoined,
        );
        final canEdit = isCreator &&
            (request.status == RequestStatus.open || request.status == RequestStatus.inProgress);

        final attachedImages = request.tags
            .where((t) => t.startsWith('img:'))
            .map((t) => t.replaceFirst('img:', ''))
            .toList();
        final visibleTags = request.tags
            .where((t) => !t.startsWith('img:') && !t.startsWith('contact:'))
            .toList();

        final statusColor = switch (request.status) {
          RequestStatus.resolved || RequestStatus.completed => AppColors.success,
          RequestStatus.inProgress => AppColors.warning,
          RequestStatus.cancelled => AppColors.error,
          _ => AppColors.primary,
        };

        return Scaffold(
          appBar: AppBar(
            title: const Text('Request details'),
            actions: [
              if (canEdit)
                IconButton(
                  tooltip: 'Edit request',
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => RequestFormScreen(
                          authProvider: widget.authProvider,
                          requestProvider: widget.requestProvider,
                          existingRequest: request,
                          onSubmitted: (_) => Navigator.of(context).pop(),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.edit_outlined),
                ),
              IconButton(
                tooltip: isFollowing ? 'Unfollow' : 'Follow',
                onPressed: () => widget.requestProvider.toggleFollow(
                  requestId: request.id,
                  userId: _actor.id,
                ),
                icon: Icon(isFollowing ? Icons.bookmark : Icons.bookmark_outline),
              ),
              IconButton(
                tooltip: 'Share',
                onPressed: () => _handleShare(request),
                icon: const Icon(Icons.share_outlined),
              ),
              IconButton(
                tooltip: 'Report',
                onPressed: () => _showReportDialog(request),
                icon: const Icon(Icons.flag_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 32),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      request.status.label,
                      style: TextStyle(fontWeight: FontWeight.w700, color: statusColor, fontSize: 12),
                    ),
                  ),
                  Chip(label: Text(request.category.label), visualDensity: VisualDensity.compact),
                  Chip(label: Text(request.priority.label), visualDensity: VisualDensity.compact),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                request.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                request.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      _MetaRow(icon: Icons.location_on_outlined, label: 'Location', value: request.location),
                      if (request.scheduledFor != null)
                        _MetaRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Target date',
                          value: DateFormatter.formatDate(request.scheduledFor!),
                        ),
                      _MetaRow(
                        icon: Icons.payments_outlined,
                        label: 'Est. budget',
                        value: request.estimatedBudget > 0
                            ? '\$${request.estimatedBudget.toStringAsFixed(2)}'
                            : 'Volunteer / Free',
                      ),
                      _MetaRow(
                        icon: Icons.groups_outlined,
                        label: 'Capacity',
                        value: '${participants.length} / ${request.maxParticipants}',
                      ),
                      _MetaRow(
                        icon: Icons.schedule_outlined,
                        label: 'Updated',
                        value: DateFormatter.formatRelative(request.updatedAt),
                      ),
                    ],
                  ),
                ),
              ),
              if (visibleTags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: visibleTags.map((t) => Chip(label: Text('#$t'))).toList(),
                ),
              ],
              if (attachedImages.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  'Attached images',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 84,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: attachedImages.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (_, index) => Container(
                      width: 132,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, color: colors.primary),
                          const SizedBox(height: 4),
                          Text(
                            attachedImages[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: hasJoined
                        ? OutlinedButton.icon(
                            onPressed: _busy ? null : () => _handleWithdraw(request),
                            icon: const Icon(Icons.logout_outlined),
                            label: const Text('Withdraw'),
                          )
                        : FilledButton.icon(
                            onPressed: (_busy || !joinDecision.isAllowed)
                                ? null
                                : () => _handleJoin(request),
                            icon: const Icon(Icons.volunteer_activism_outlined),
                            label: Text(isCreator ? 'Your request' : 'Join to help'),
                          ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => _showContactDialog(request),
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Contact'),
                  ),
                ],
              ),
              if (!hasJoined && !joinDecision.isAllowed && joinDecision.reason != null) ...[
                const SizedBox(height: 6),
                Text(
                  joinDecision.reason!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: 22),
              Text(
                'Participants (${participants.length})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              if (participants.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'No volunteers or providers have joined yet.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ),
                )
              else
                ...participants.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(child: Text(p.userName.isNotEmpty ? p.userName[0] : '?')),
                        title: Text(p.userName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          p.note.isNotEmpty
                              ? p.note
                              : 'Joined ${DateFormatter.formatRelative(p.joinedAt)}',
                        ),
                        trailing: Text(p.status.label, style: Theme.of(context).textTheme.labelSmall),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 17, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
