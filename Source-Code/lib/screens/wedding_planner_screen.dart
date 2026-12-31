import 'package:material_ui/material_ui.dart';

import '../models/wedding_plan.dart';
import '../services/wedding_plan_service.dart';
import '../widgets/app_state_panel.dart';
import '../widgets/glass_widgets.dart';

class WeddingPlannerScreen extends StatefulWidget {
  const WeddingPlannerScreen({super.key});

  @override
  State<WeddingPlannerScreen> createState() => _WeddingPlannerScreenState();
}

class _WeddingPlannerScreenState extends State<WeddingPlannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _budgetController = TextEditingController();
  final _planService = WeddingPlanService();
  String _culture = 'Indian';
  String _role = 'Bride';
  String _attire = 'Lehenga choli';
  String _palette = 'Royal blue';
  final Set<String> _selectedEvents = {'Mehendi', 'Wedding ceremony'};
  final List<WeddingMilestone> _milestones = [];
  DateTime? _weddingDate;
  WeddingPlan? _savedPlan;
  String? _error;
  Object? _loadError;
  Object? _saveError;
  String? _successMessage;
  bool _loading = true;
  bool _saving = false;

  static const _cultures = [
    'Indian',
    'South Asian',
    'East Asian',
    'African',
    'European',
  ];
  static const _roles = ['Bride', 'Groom', 'Family', 'Guest'];
  static const _attireOptions = [
    'Lehenga choli',
    'Sari',
    'Sherwani',
    'Sharara / gharara',
    'Hanbok',
    'Uchikake',
    'Agbada',
    'Aso ebi',
    'Ceremony formalwear',
    'Custom / other',
  ];
  static const _palettes = [
    'Royal blue',
    'Blue & violet',
    'Ivory & gold',
    'Emerald & gold',
    'Ruby & gold',
    'Custom palette',
  ];
  static const _events = [
    'Mehendi',
    'Pre-wedding shoot',
    'Reception',
    'Wedding ceremony',
    'After-party',
  ];

  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _loadPlan({bool showLoading = false}) async {
    if (showLoading && mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
    try {
      final plan = await _planService.load();
      if (!mounted) return;
      setState(() {
        if (plan != null) {
          _culture = plan.culture;
          _role = plan.role;
          _attire = plan.attire;
          _palette = plan.palette;
          _selectedEvents
            ..clear()
            ..addAll(plan.events);
          _milestones
            ..clear()
            ..addAll(plan.milestones);
          _weddingDate = plan.weddingDate;
          _budgetController.text = plan.budget.toStringAsFixed(2);
          _savedPlan = plan;
        }
        _loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = error;
        });
      }
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _weddingDate ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 20),
    );
    if (selected != null) {
      setState(() {
        _weddingDate = selected;
        _error = null;
      });
    }
  }

  Future<void> _addMilestone() async {
    final milestone = await showDialog<WeddingMilestone>(
      context: context,
      builder: (context) =>
          _MilestoneDialog(initialDate: _weddingDate ?? DateTime.now()),
    );
    if (milestone != null && mounted) {
      setState(() => _milestones.add(milestone));
    }
  }

  Future<void> _editMilestone(int index) async {
    final milestone = _milestones[index];
    final updated = await showDialog<WeddingMilestone>(
      context: context,
      builder: (context) => _MilestoneDialog(
        initialDate: milestone.dueDate,
        milestone: milestone,
      ),
    );
    if (updated != null && mounted) {
      setState(() => _milestones[index] = updated);
    }
  }

  Future<void> _savePlan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_weddingDate == null) {
      setState(() => _error = 'Choose a wedding date.');
      return;
    }
    if (_selectedEvents.isEmpty) {
      setState(() => _error = 'Select at least one event.');
      return;
    }

    final plan = WeddingPlan(
      weddingDate: _weddingDate!,
      culture: _culture,
      role: _role,
      attire: _attire,
      palette: _palette,
      budget: double.parse(_budgetController.text.trim()),
      events: _events.where(_selectedEvents.contains).toList(),
      milestones: List.unmodifiable(_milestones),
    );
    setState(() {
      _saving = true;
      _error = null;
      _saveError = null;
      _successMessage = null;
    });
    try {
      await _planService.save(plan);
      if (mounted) {
        setState(() {
          _savedPlan = plan;
          _successMessage = 'Wedding plan saved on this device.';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wedding plan saved on this device.')),
        );
      }
    } catch (error) {
      if (mounted) setState(() => _saveError = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;
    final colors = Theme.of(context).colorScheme;
    final completedMilestones = _milestones
        .where((milestone) => milestone.isCompleted)
        .length;
    final timelineProgress = _milestones.isEmpty
        ? 0.0
        : completedMilestones / _milestones.length;
    final timelineOrder = List.generate(_milestones.length, (index) => index)
      ..sort(
        (left, right) =>
            _milestones[left].dueDate.compareTo(_milestones[right].dueDate),
      );

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: _loading
            ? const AppStatePanel(
                kind: AppStateKind.loading,
                title: 'Loading your plan',
                message: 'Getting your saved wedding details.',
              )
            : _loadError != null
            ? AppStatePanel(
                kind: AppStateKind.error,
                title: 'Could not load your plan',
                message: _loadError.toString(),
                actionLabel: 'Try again',
                onAction: () => _loadPlan(showLoading: true),
              )
            : ListView(
                key: const Key('wedding-planner-scroll'),
                padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 112),
                children: [
                  Text(
                    'Wedding planner',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Plan your date, attire, colours, and budget.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (_saving) ...[
                    const SizedBox(height: 12),
                    const AppStatePanel(
                      kind: AppStateKind.loading,
                      title: 'Saving your plan',
                      message: 'Keeping your celebration details up to date.',
                      compact: true,
                    ),
                  ] else if (_saveError != null) ...[
                    const SizedBox(height: 12),
                    AppStatePanel(
                      kind: AppStateKind.error,
                      title: 'Plan not saved',
                      message: _saveError.toString(),
                      actionLabel: 'Dismiss',
                      onAction: () => setState(() => _saveError = null),
                      compact: true,
                    ),
                  ] else if (_successMessage != null) ...[
                    const SizedBox(height: 12),
                    AppStatePanel(
                      kind: AppStateKind.success,
                      title: 'Success',
                      message: _successMessage!,
                      compact: true,
                    ),
                  ],
                  const SizedBox(height: 20),
                  GlassContainer(
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionTitle('Wedding date'),
                          const SizedBox(height: 9),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              key: const Key('wedding-date'),
                              onPressed: _selectDate,
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(50),
                                alignment: Alignment.centerLeft,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: const Icon(Icons.calendar_month_outlined),
                              label: Text(
                                _weddingDate == null
                                    ? 'Choose your date'
                                    : _formatDate(_weddingDate!),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          const _SectionTitle('Celebration'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _cultures.map((culture) {
                              return ChoiceChip(
                                key: Key(
                                  'plan-culture-${culture.toLowerCase().replaceAll(' ', '-')}',
                                ),
                                label: Text(culture),
                                selected: _culture == culture,
                                onSelected: (_) =>
                                    setState(() => _culture = culture),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          const _SectionTitle('Planning for'),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _roles.map((role) {
                              return ChoiceChip(
                                label: Text(role),
                                selected: _role == role,
                                onSelected: (_) => setState(() => _role = role),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 18),
                          const _SectionTitle('Attire'),
                          const SizedBox(height: 9),
                          DropdownButtonFormField<String>(
                            key: const Key('plan-attire'),
                            initialValue: _attire,
                            decoration: const InputDecoration(
                              labelText: 'Outfit direction',
                              prefixIcon: Icon(Icons.checkroom_outlined),
                            ),
                            items: _attireOptions
                                .map(
                                  (attire) => DropdownMenuItem(
                                    value: attire,
                                    child: Text(attire),
                                  ),
                                )
                                .toList(),
                            onChanged: (attire) {
                              if (attire != null) {
                                setState(() => _attire = attire);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          const _SectionTitle('Colour direction'),
                          const SizedBox(height: 9),
                          DropdownButtonFormField<String>(
                            key: const Key('plan-colour'),
                            initialValue: _palette,
                            decoration: const InputDecoration(
                              labelText: 'Palette',
                              prefixIcon: Icon(Icons.palette_outlined),
                            ),
                            items: _palettes
                                .map(
                                  (palette) => DropdownMenuItem(
                                    value: palette,
                                    child: Text(palette),
                                  ),
                                )
                                .toList(),
                            onChanged: (palette) {
                              if (palette != null) {
                                setState(() => _palette = palette);
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          const _SectionTitle('Budget'),
                          const SizedBox(height: 9),
                          TextFormField(
                            key: const Key('plan-budget'),
                            controller: _budgetController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Wardrobe budget',
                              hintText: 'Enter amount in your currency',
                              prefixIcon: Icon(
                                Icons.account_balance_wallet_outlined,
                              ),
                            ),
                            validator: (value) {
                              final budget = double.tryParse(
                                value?.trim() ?? '',
                              );
                              if (budget == null ||
                                  !budget.isFinite ||
                                  budget <= 0) {
                                return 'Enter a budget greater than zero.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 18),
                          const _SectionTitle('Events to plan'),
                          const SizedBox(height: 6),
                          for (final event in _events)
                            CheckboxListTile(
                              key: Key(
                                'plan-event-${event.toLowerCase().replaceAll(RegExp(r'[^a-z]+'), '-')}',
                              ),
                              contentPadding: EdgeInsets.zero,
                              value: _selectedEvents.contains(event),
                              controlAffinity: ListTileControlAffinity.leading,
                              title: Text(event),
                              onChanged: (value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedEvents.add(event);
                                  } else {
                                    _selectedEvents.remove(event);
                                  }
                                });
                              },
                            ),
                          const SizedBox(height: 12),
                          const _SectionTitle('Planner timeline'),
                          const SizedBox(height: 6),
                          Text(
                            'Your outfit tasks, ordered by due date.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            key: const Key('planner-timeline-progress'),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer.withValues(
                                alpha: 0.44,
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text(
                                        'Timeline progress',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${(timelineProgress * 100).round()}%',
                                      style: TextStyle(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: timelineProgress,
                                    minHeight: 8,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '$completedMilestones of ${_milestones.length} tasks complete',
                                  key: const Key('planner-timeline-count'),
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            key: const Key('add-plan-milestone'),
                            onPressed: _addMilestone,
                            icon: const Icon(Icons.add_task_outlined),
                            label: const Text('Add milestone'),
                          ),
                          if (_milestones.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: AppStatePanel(
                                kind: AppStateKind.empty,
                                title: 'No milestones yet',
                                message:
                                    'Add a milestone to start your timeline.',
                                compact: true,
                              ),
                            ),
                          ...timelineOrder.asMap().entries.map((entry) {
                            final order = entry.key;
                            final index = entry.value;
                            return _MilestoneTile(
                              key: Key('plan-milestone-$index'),
                              index: index,
                              isLast: order == timelineOrder.length - 1,
                              milestone: _milestones[index],
                              onEdit: () => _editMilestone(index),
                              onCompletionChanged: (isCompleted) {
                                setState(() {
                                  _milestones[index] = _milestones[index]
                                      .copyWith(isCompleted: isCompleted);
                                });
                              },
                              onDelete: () =>
                                  setState(() => _milestones.removeAt(index)),
                            );
                          }),
                          if (_error != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              _error!,
                              style: TextStyle(
                                color: colors.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              key: const Key('save-wedding-plan'),
                              onPressed: _saving ? null : _savePlan,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(54),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              icon: _saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.save_outlined),
                              label: Text(
                                _savedPlan == null
                                    ? 'Save wedding plan'
                                    : 'Update wedding plan',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_savedPlan != null) ...[
                    const SizedBox(height: 14),
                    GlassContainer(
                      radius: 20,
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
                              ),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.auto_awesome_outlined,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Your plan is saved',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${_formatDate(_savedPlan!.weddingDate)} · ${_savedPlan!.attire} · ${_savedPlan!.palette}',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Budget ${_savedPlan!.budget.toStringAsFixed(2)} in your currency',
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w800),
    );
  }
}

class _MilestoneTile extends StatelessWidget {
  const _MilestoneTile({
    super.key,
    required this.index,
    required this.isLast,
    required this.milestone,
    required this.onEdit,
    required this.onCompletionChanged,
    required this.onDelete,
  });

  final int index;
  final bool isLast;
  final WeddingMilestone milestone;
  final VoidCallback onEdit;
  final ValueChanged<bool> onCompletionChanged;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final priority = milestone.priority.name;
    final priorityLabel =
        '${priority[0].toUpperCase()}${priority.substring(1)} priority';
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.56),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Checkbox(
                  key: Key('milestone-completion-$index'),
                  value: milestone.isCompleted,
                  onChanged: (value) => onCompletionChanged(value ?? false),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 20,
                    color: colors.primary.withValues(alpha: 0.4),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    milestone.title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: milestone.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${_formatDate(milestone.dueDate)} · $priorityLabel · ${milestone.isCompleted ? 'Complete' : 'Pending'}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            key: Key('edit-plan-milestone-$index'),
            tooltip: 'Edit milestone',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            key: Key('remove-plan-milestone-$index'),
            tooltip: 'Remove milestone',
            onPressed: onDelete,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}

class _MilestoneDialog extends StatefulWidget {
  const _MilestoneDialog({required this.initialDate, this.milestone});

  final DateTime initialDate;
  final WeddingMilestone? milestone;

  @override
  State<_MilestoneDialog> createState() => _MilestoneDialogState();
}

class _MilestoneDialogState extends State<_MilestoneDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  late DateTime _dueDate;
  late WeddingMilestonePriority _priority;

  @override
  void initState() {
    super.initState();
    _dueDate = widget.milestone?.dueDate ?? widget.initialDate;
    _priority = widget.milestone?.priority ?? WeddingMilestonePriority.medium;
    _titleController.text = widget.milestone?.title ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _dueDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 20),
    );
    if (selected != null) setState(() => _dueDate = selected);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      WeddingMilestone(
        title: _titleController.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.milestone != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit milestone' : 'Add milestone'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                key: const Key('milestone-title'),
                controller: _titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Milestone'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a milestone.'
                    : null,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('milestone-date'),
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(_formatDate(_dueDate)),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<WeddingMilestonePriority>(
                key: const Key('milestone-priority'),
                initialValue: _priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: WeddingMilestonePriority.values
                    .map(
                      (priority) => DropdownMenuItem(
                        value: priority,
                        child: Text(
                          '${priority.name[0].toUpperCase()}${priority.name.substring(1)}',
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (priority) {
                  if (priority != null) setState(() => _priority = priority);
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-plan-milestone'),
          onPressed: _save,
          child: Text(isEditing ? 'Save changes' : 'Add'),
        ),
      ],
    );
  }
}

String _formatDate(DateTime date) {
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
