import 'package:material_ui/material_ui.dart';

import '../models/wedding_visit.dart';
import '../services/visit_service.dart';
import '../widgets/app_state_panel.dart';
import '../widgets/glass_widgets.dart';

class VisitListScreen extends StatefulWidget {
  const VisitListScreen({super.key});

  @override
  State<VisitListScreen> createState() => _VisitListScreenState();
}

class _VisitListScreenState extends State<VisitListScreen> {
  final _service = VisitService();
  List<WeddingVisit> _visits = [];
  VisitStatus? _statusFilter;
  bool _favoritesOnly = false;
  bool _loading = true;
  Object? _loadError;
  Object? _actionError;
  String? _successMessage;
  bool _savingChanges = false;

  @override
  void initState() {
    super.initState();
    _loadVisits();
  }

  Future<void> _loadVisits() async {
    try {
      final visits = await _service.load();
      if (mounted) {
        setState(() {
          _visits = visits;
          _loadError = null;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error;
          _loading = false;
        });
      }
    }
  }

  List<WeddingVisit> get _filteredVisits => _visits.where((visit) {
    final matchesStatus =
        _statusFilter == null || visit.status == _statusFilter;
    final matchesFavorites = !_favoritesOnly || visit.isFavorite;
    return matchesStatus && matchesFavorites;
  }).toList();

  Future<void> _openEditor([WeddingVisit? visit]) async {
    final result = await showDialog<WeddingVisit>(
      context: context,
      builder: (context) => _VisitEditorDialog(visit: visit),
    );
    if (result == null) return;
    await _saveAndRefresh(
      () => _service.save(result),
      successMessage: 'Visit saved.',
    );
  }

  Future<void> _updateVisit(WeddingVisit visit) async {
    await _saveAndRefresh(
      () => _service.save(visit),
      successMessage: 'Visit updated.',
    );
  }

  Future<void> _saveAndRefresh(
    Future<void> Function() save, {
    required String successMessage,
  }) async {
    setState(() {
      _savingChanges = true;
      _actionError = null;
      _successMessage = null;
    });
    try {
      await save();
      await _loadVisits();
      if (mounted && _loadError == null) {
        setState(() => _successMessage = successMessage);
      }
    } catch (error) {
      if (mounted) setState(() => _actionError = error);
    } finally {
      if (mounted) setState(() => _savingChanges = false);
    }
  }

  Future<void> _deleteVisit(WeddingVisit visit) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove visit?'),
        content: Text('Remove ${visit.place} from your visit list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm-delete-visit'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;
    await _saveAndRefresh(
      () => _service.delete(visit.id),
      successMessage: 'Visit removed.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;
    final filtered = _filteredVisits;
    final colors = Theme.of(context).colorScheme;

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 112),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Visit list',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                FilledButton.icon(
                  key: const Key('add-visit'),
                  onPressed: () => _openEditor(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add visit'),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Keep boutiques, designers, and fittings in one place.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    key: const Key('visit-filter-all'),
                    label: const Text('All'),
                    selected: _statusFilter == null,
                    onSelected: (_) => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in VisitStatus.values) ...[
                    ChoiceChip(
                      key: Key('visit-filter-${status.name}'),
                      label: Text(status.label),
                      selected: _statusFilter == status,
                      onSelected: (_) => setState(() => _statusFilter = status),
                    ),
                    const SizedBox(width: 8),
                  ],
                  FilterChip(
                    key: const Key('visit-favorites-filter'),
                    selected: _favoritesOnly,
                    avatar: Icon(
                      _favoritesOnly
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                    ),
                    label: const Text('Favorites'),
                    onSelected: (value) =>
                        setState(() => _favoritesOnly = value),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _loading
                  ? const AppStatePanel(
                      key: ValueKey('visits-loading'),
                      kind: AppStateKind.loading,
                      title: 'Loading visits',
                      message: 'Getting your saved appointments.',
                    )
                  : _loadError != null
                  ? AppStatePanel(
                      key: const ValueKey('visits-error'),
                      kind: AppStateKind.error,
                      title: 'Could not load visits',
                      message: _loadError.toString(),
                      actionLabel: 'Try again',
                      onAction: _loadVisits,
                    )
                  : Column(
                      key: const ValueKey('visits-content'),
                      children: [
                        if (filtered.isEmpty)
                          AppStatePanel(
                            kind: AppStateKind.empty,
                            title: _visits.isEmpty
                                ? 'No visits planned yet'
                                : 'No visits match this filter',
                            message: _visits.isEmpty
                                ? 'Add a boutique, designer, or fitting to get started.'
                                : 'Try another status or turn off Favorites.',
                            actionLabel: _visits.isEmpty
                                ? 'Plan a visit'
                                : null,
                            onAction: _visits.isEmpty ? _openEditor : null,
                          )
                        else
                          for (final visit in filtered) ...[
                            _VisitCard(
                              visit: visit,
                              onEdit: () => _openEditor(visit),
                              onDelete: () => _deleteVisit(visit),
                              onFavoriteChanged: (value) => _updateVisit(
                                visit.copyWith(isFavorite: value),
                              ),
                              onStatusChanged: (status) =>
                                  _updateVisit(visit.copyWith(status: status)),
                              onImportanceChanged: (importance) => _updateVisit(
                                visit.copyWith(importance: importance),
                              ),
                              onChecklistChanged: (checklist) => _updateVisit(
                                visit.copyWith(checklist: checklist),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        if (_savingChanges)
                          const AppStatePanel(
                            kind: AppStateKind.loading,
                            title: 'Saving changes',
                            message: 'Updating your visit list.',
                            compact: true,
                          )
                        else if (_actionError != null)
                          AppStatePanel(
                            kind: AppStateKind.error,
                            title: 'Changes were not saved',
                            message: _actionError.toString(),
                            actionLabel: 'Dismiss',
                            onAction: () => setState(() => _actionError = null),
                            compact: true,
                          )
                        else if (_successMessage != null)
                          AppStatePanel(
                            kind: AppStateKind.success,
                            title: 'Saved',
                            message: _successMessage!,
                            compact: true,
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({
    required this.visit,
    required this.onEdit,
    required this.onDelete,
    required this.onFavoriteChanged,
    required this.onStatusChanged,
    required this.onImportanceChanged,
    required this.onChecklistChanged,
  });

  final WeddingVisit visit;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<bool> onFavoriteChanged;
  final ValueChanged<VisitStatus> onStatusChanged;
  final ValueChanged<VisitImportance> onImportanceChanged;
  final ValueChanged<List<VisitChecklistItem>> onChecklistChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassContainer(
      key: Key('visit-card-${visit.id}'),
      radius: 21,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  visit.place,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                key: Key('favorite-visit-${visit.id}'),
                tooltip: visit.isFavorite
                    ? 'Remove favorite'
                    : 'Add to favorites',
                onPressed: () => onFavoriteChanged(!visit.isFavorite),
                color: colors.primary,
                icon: Icon(
                  visit.isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Visit actions',
                onSelected: (action) {
                  if (action == 'edit') onEdit();
                  if (action == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit visit')),
                  PopupMenuItem(value: 'delete', child: Text('Remove visit')),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 17,
                color: colors.primary,
              ),
              const SizedBox(width: 7),
              Text(
                _formatDate(visit.date),
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.place_outlined, size: 17, color: colors.primary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  visit.location.isEmpty ? 'Location not set' : visit.location,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colors.onSurfaceVariant),
                ),
              ),
            ],
          ),
          if (visit.notes.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              visit.notes,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.35),
            ),
          ],
          const SizedBox(height: 10),
          DropdownButtonFormField<VisitImportance>(
            key: Key('visit-importance-${visit.id}'),
            initialValue: visit.importance,
            decoration: const InputDecoration(
              labelText: 'Importance',
              isDense: true,
              prefixIcon: Icon(Icons.priority_high_rounded),
            ),
            items: VisitImportance.values
                .map(
                  (importance) => DropdownMenuItem(
                    value: importance,
                    child: Text(importance.label),
                  ),
                )
                .toList(),
            onChanged: (importance) {
              if (importance != null) onImportanceChanged(importance);
            },
          ),
          if (visit.checklist.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Checklist · ${visit.checklist.where((item) => item.isDone).length}/${visit.checklist.length}',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            for (final item in visit.checklist)
              CheckboxListTile(
                key: Key('visit-checklist-${visit.id}-${item.id}'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                controlAffinity: ListTileControlAffinity.leading,
                value: item.isDone,
                title: Text(
                  item.label,
                  style: item.isDone
                      ? const TextStyle(decoration: TextDecoration.lineThrough)
                      : null,
                ),
                onChanged: (value) {
                  final updated = visit.checklist
                      .map(
                        (candidate) => candidate.id == item.id
                            ? candidate.copyWith(isDone: value ?? false)
                            : candidate,
                      )
                      .toList();
                  onChecklistChanged(updated);
                },
              ),
          ],
          const SizedBox(height: 10),
          DropdownButtonFormField<VisitStatus>(
            key: Key('visit-status-${visit.id}'),
            initialValue: visit.status,
            decoration: const InputDecoration(
              labelText: 'Status',
              isDense: true,
              prefixIcon: Icon(Icons.track_changes_outlined),
            ),
            items: VisitStatus.values
                .map(
                  (status) => DropdownMenuItem(
                    value: status,
                    child: Text(status.label),
                  ),
                )
                .toList(),
            onChanged: (status) {
              if (status != null) onStatusChanged(status);
            },
          ),
        ],
      ),
    );
  }

  static String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _VisitEditorDialog extends StatefulWidget {
  const _VisitEditorDialog({this.visit});

  final WeddingVisit? visit;

  @override
  State<_VisitEditorDialog> createState() => _VisitEditorDialogState();
}

class _VisitEditorDialogState extends State<_VisitEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _placeController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;
  late final TextEditingController _checklistController;
  late DateTime _date;
  late VisitStatus _status;
  late VisitImportance _importance;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    final visit = widget.visit;
    _placeController = TextEditingController(text: visit?.place ?? '');
    _locationController = TextEditingController(text: visit?.location ?? '');
    _notesController = TextEditingController(text: visit?.notes ?? '');
    _checklistController = TextEditingController(
      text: visit?.checklist.map((item) => item.label).join('\n') ?? '',
    );
    _date = visit?.date ?? DateTime.now();
    _status = visit?.status ?? VisitStatus.planned;
    _importance = visit?.importance ?? VisitImportance.normal;
    _isFavorite = visit?.isFavorite ?? false;
  }

  @override
  void dispose() {
    _placeController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    _checklistController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null) setState(() => _date = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final previous = widget.visit;
    final oldChecklist = previous?.checklist ?? const <VisitChecklistItem>[];
    final checklistLines = _checklistController.text
        .split('\n')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
    final usedIds = <String>{};
    final checklist = <VisitChecklistItem>[];
    for (final entry in checklistLines.asMap().entries) {
      final matches = oldChecklist
          .where(
            (item) => item.label == entry.value && !usedIds.contains(item.id),
          )
          .toList();
      final existing = matches.isEmpty ? null : matches.first;
      final id =
          existing?.id ??
          '${DateTime.now().microsecondsSinceEpoch}-${entry.key}';
      usedIds.add(id);
      checklist.add(
        VisitChecklistItem(
          id: id,
          label: entry.value,
          isDone: existing?.isDone ?? false,
        ),
      );
    }
    Navigator.pop(
      context,
      WeddingVisit(
        id: previous?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        place: _placeController.text.trim(),
        date: _date,
        notes: _notesController.text.trim(),
        isFavorite: _isFavorite,
        status: _status,
        location: _locationController.text.trim(),
        importance: _importance,
        checklist: checklist,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.visit == null ? 'Add a visit' : 'Edit visit'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('visit-place'),
                  controller: _placeController,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Place',
                    hintText: 'Boutique, designer, or fitting',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Enter a place.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('visit-location'),
                  controller: _locationController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'Address or area',
                    prefixIcon: Icon(Icons.place_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  key: const Key('visit-date'),
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_VisitCard._formatDate(_date)),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('visit-notes'),
                  controller: _notesController,
                  maxLines: 3,
                  maxLength: 400,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'What to ask, try, or bring',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.notes_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<VisitStatus>(
                  key: const Key('visit-editor-status'),
                  initialValue: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status',
                    prefixIcon: Icon(Icons.track_changes_outlined),
                  ),
                  items: VisitStatus.values
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                      )
                      .toList(),
                  onChanged: (status) {
                    if (status != null) setState(() => _status = status);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<VisitImportance>(
                  key: const Key('visit-editor-importance'),
                  initialValue: _importance,
                  decoration: const InputDecoration(
                    labelText: 'Importance',
                    prefixIcon: Icon(Icons.priority_high_rounded),
                  ),
                  items: VisitImportance.values
                      .map(
                        (importance) => DropdownMenuItem(
                          value: importance,
                          child: Text(importance.label),
                        ),
                      )
                      .toList(),
                  onChanged: (importance) {
                    if (importance != null) {
                      setState(() => _importance = importance);
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('visit-checklist-input'),
                  controller: _checklistController,
                  maxLines: 3,
                  maxLength: 300,
                  decoration: const InputDecoration(
                    labelText: 'Checklist',
                    hintText: 'One item per line',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.checklist_rounded),
                  ),
                ),
                SwitchListTile(
                  key: const Key('visit-favorite'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Add to favorites'),
                  value: _isFavorite,
                  onChanged: (value) => setState(() => _isFavorite = value),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-visit'),
          onPressed: _save,
          child: const Text('Save visit'),
        ),
      ],
    );
  }
}
