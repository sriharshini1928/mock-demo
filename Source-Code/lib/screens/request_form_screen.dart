import 'package:material_ui/material_ui.dart';

import '../models/app_user.dart';
import '../models/service_category.dart';
import '../models/service_request.dart';
import '../providers/auth_provider.dart';
import '../providers/request_provider.dart';
import '../utils/date_formatter.dart';
import '../utils/validators.dart';

enum ContactPreference {
  inApp('In-app chat'),
  phone('Phone call'),
  email('Email');

  const ContactPreference(this.label);
  final String label;
}

class RequestFormScreen extends StatefulWidget {
  const RequestFormScreen({
    super.key,
    required this.authProvider,
    required this.requestProvider,
    this.existingRequest,
    this.onSubmitted,
  });

  final AuthProvider authProvider;
  final RequestProvider requestProvider;
  final ServiceRequest? existingRequest;
  final ValueChanged<ServiceRequest>? onSubmitted;

  @override
  State<RequestFormScreen> createState() => _RequestFormScreenState();
}

class _RequestFormScreenState extends State<RequestFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _budgetController = TextEditingController();
  final _participantsController = TextEditingController(text: '1');
  final _tagInputController = TextEditingController();
  final _attachmentInputController = TextEditingController();

  ServiceCategory _category = ServiceCategory.plumbing;
  RequestPriority _priority = RequestPriority.medium;
  bool _isUrgent = false;
  DateTime? _targetDate;
  ContactPreference _contactPreference = ContactPreference.inApp;
  final List<String> _tags = [];
  final List<String> _attachments = [];
  bool _isSubmitting = false;

  bool get _isEditing => widget.existingRequest != null;
  bool get _isEditEligible {
    final req = widget.existingRequest;
    if (req == null) return true;
    return req.status == RequestStatus.open || req.status == RequestStatus.inProgress;
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRequest;
    if (existing != null) {
      _titleController.text = existing.title;
      _descriptionController.text = existing.description;
      _locationController.text = existing.location;
      _budgetController.text =
          existing.estimatedBudget > 0 ? existing.estimatedBudget.toStringAsFixed(0) : '';
      _participantsController.text = existing.maxParticipants.toString();
      _category = existing.category;
      _priority = existing.priority;
      _isUrgent = existing.priority == RequestPriority.urgent;
      _targetDate = existing.scheduledFor;
      _tags.addAll(existing.tags);
    } else {
      final loc = widget.authProvider.currentUser?.location ?? '';
      if (loc.isNotEmpty) _locationController.text = loc;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _budgetController.dispose();
    _participantsController.dispose();
    _tagInputController.dispose();
    _attachmentInputController.dispose();
    super.dispose();
  }

  void _addTag() {
    final raw = _tagInputController.text.trim().toLowerCase();
    if (raw.isEmpty || _tags.contains(raw)) return;
    setState(() {
      _tags.add(raw);
      _tagInputController.clear();
    });
  }

  void _addAttachment() {
    final raw = _attachmentInputController.text.trim();
    if (raw.isEmpty || _attachments.contains(raw)) return;
    setState(() {
      _attachments.add(raw);
      _attachmentInputController.clear();
    });
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  Future<void> _submit() async {
    // Duplicate-submit protection
    if (_isSubmitting || !_isEditEligible) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final actor = widget.authProvider.currentUser ??
        AppUser(
          id: 'u_maya',
          name: 'Maya Rao',
          email: 'maya@servixa.local',
          role: UserRole.member,
          joinedAt: DateTime.now(),
        );

    setState(() => _isSubmitting = true);
    try {
      final now = DateTime.now();
      final effectivePriority = _isUrgent ? RequestPriority.urgent : _priority;
      final budget = double.tryParse(_budgetController.text.trim()) ?? 0.0;
      final maxParticipants = int.tryParse(_participantsController.text.trim()) ?? 1;

      final combinedTags = <String>{
        ..._tags,
        'contact:${_contactPreference.name}',
        ..._attachments.map((a) => 'img:$a'),
      }.toList();

      final existing = widget.existingRequest;
      final request = ServiceRequest(
        id: existing?.id ?? 'req_${now.microsecondsSinceEpoch}',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _category,
        status: existing?.status ?? RequestStatus.open,
        priority: effectivePriority,
        createdByUserId: existing?.createdByUserId ?? actor.id,
        assignedToUserId: existing?.assignedToUserId,
        location: _locationController.text.trim(),
        scheduledFor: _targetDate,
        estimatedBudget: budget,
        maxParticipants: maxParticipants,
        tags: combinedTags,
        createdAt: existing?.createdAt ?? now,
        updatedAt: now,
      );

      final ok = _isEditing
          ? await widget.requestProvider.updateRequest(request: request, actor: actor)
          : await widget.requestProvider.createRequest(request: request, actor: actor);

      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'Request updated.' : 'Service request posted!'),
          ),
        );
        if (!_isEditing) {
          _titleController.clear();
          _descriptionController.clear();
          _budgetController.clear();
          _tags.clear();
          _attachments.clear();
          _targetDate = null;
          _isUrgent = false;
          _priority = RequestPriority.medium;
        }
        widget.onSubmitted?.call(request);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.requestProvider.errorMessage ?? 'Could not save request.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit request' : 'Create request'),
      ),
      body: !_isEditEligible
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Only Open or In Progress requests can be edited.',
                  style: Theme.of(context).textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  TextFormField(
                    controller: _titleController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Request title',
                      hintText: 'e.g., Fix leaking kitchen tap',
                      prefixIcon: Icon(Icons.title),
                    ),
                    validator: AppValidators.title,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Describe the issue, tools needed, and access notes',
                    ),
                    validator: AppValidators.description,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ServiceCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: ServiceCategory.values
                        .map(
                          (cat) => DropdownMenuItem(value: cat, child: Text(cat.label)),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      labelText: 'Location / neighbourhood',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                    validator: AppValidators.location,
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final budgetField = TextFormField(
                        controller: _budgetController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Est. budget (optional)',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: AppValidators.budget,
                      );
                      final participantsField = TextFormField(
                        controller: _participantsController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Max participants',
                          prefixIcon: Icon(Icons.groups_outlined),
                        ),
                        validator: AppValidators.maxParticipants,
                      );
                      if (constraints.maxWidth < 380) {
                        return Column(
                          children: [
                            budgetField,
                            const SizedBox(height: 12),
                            participantsField,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: budgetField),
                          const SizedBox(width: 12),
                          Expanded(child: participantsField),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: RequestPriority.values.map((p) {
                      return ChoiceChip(
                        label: Text(p.label),
                        selected: (_isUrgent ? RequestPriority.urgent : _priority) == p,
                        onSelected: (_) => setState(() {
                          _priority = p;
                          _isUrgent = p == RequestPriority.urgent;
                        }),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Mark as Urgent'),
                    subtitle: const Text('Highlights request on Home and Urgent filters'),
                    value: _isUrgent,
                    onChanged: (v) => setState(() {
                      _isUrgent = v;
                      if (v) _priority = RequestPriority.urgent;
                    }),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Target completion date'),
                    subtitle: Text(
                      _targetDate == null ? 'Not set (optional)' : DateFormatter.formatDate(_targetDate!),
                    ),
                    trailing: TextButton(
                      onPressed: _pickTargetDate,
                      child: Text(_targetDate == null ? 'Pick date' : 'Change'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Contact preference',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<ContactPreference>(
                      segments: ContactPreference.values
                          .map((pref) => ButtonSegment(value: pref, label: Text(pref.label)))
                          .toList(),
                      selected: {_contactPreference},
                      onSelectionChanged: (sel) => setState(() => _contactPreference = sel.first),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _tagInputController,
                          decoration: const InputDecoration(
                            labelText: 'Add tag',
                            hintText: 'e.g., sink, weekend',
                          ),
                          onSubmitted: (_) => _addTag(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Add tag',
                        onPressed: _addTag,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  if (_tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _tags
                          .map(
                            (tag) => InputChip(
                              label: Text('#$tag'),
                              onDeleted: () => setState(() => _tags.remove(tag)),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _attachmentInputController,
                          decoration: const InputDecoration(
                            labelText: 'Image attachment (optional)',
                            hintText: 'Photo filename or local label',
                            prefixIcon: Icon(Icons.image_outlined),
                          ),
                          onSubmitted: (_) => _addAttachment(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Attach image label',
                        onPressed: _addAttachment,
                        icon: const Icon(Icons.attach_file),
                      ),
                    ],
                  ),
                  if (_attachments.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _attachments
                          .map(
                            (img) => InputChip(
                              avatar: Icon(Icons.photo_outlined, size: 16, color: colors.primary),
                              label: Text(img),
                              onDeleted: () => setState(() => _attachments.remove(img)),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                  const SizedBox(height: 22),
                  FilledButton.icon(
                    onPressed: _isSubmitting ? null : _submit,
                    icon: _isSubmitting
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_isEditing ? Icons.save_outlined : Icons.send_outlined),
                    label: Text(_isEditing ? 'Save changes' : 'Post request'),
                  ),
                ],
                ),
              ),
            ),
    );
  }
}
