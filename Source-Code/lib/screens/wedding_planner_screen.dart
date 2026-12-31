import 'package:material_ui/material_ui.dart';

import '../models/wedding_plan.dart';
import '../services/wedding_plan_service.dart';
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
  DateTime? _weddingDate;
  WeddingPlan? _savedPlan;
  String? _error;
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

  Future<void> _loadPlan() async {
    final plan = await _planService.load();
    if (!mounted) return;
    if (plan != null) {
      setState(() {
        _culture = plan.culture;
        _role = plan.role;
        _attire = plan.attire;
        _palette = plan.palette;
        _selectedEvents
          ..clear()
          ..addAll(plan.events);
        _weddingDate = plan.weddingDate;
        _budgetController.text = plan.budget.toStringAsFixed(2);
        _savedPlan = plan;
        _loading = false;
      });
    } else {
      setState(() => _loading = false);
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
    );
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await _planService.save(plan);
      if (mounted) {
        setState(() => _savedPlan = plan);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Wedding plan saved on this device.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;
    final colors = Theme.of(context).colorScheme;

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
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
