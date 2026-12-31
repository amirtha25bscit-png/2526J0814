import 'package:material_ui/material_ui.dart';

import '../widgets/glass_widgets.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _culture = 'Indian';
  String _role = 'Bride';
  String _palette = 'Royal blue';
  final Set<String> _selected = {'Mehendi', 'Wedding ceremony'};

  static const _cultures = [
    'Indian',
    'South Asian',
    'East Asian',
    'African',
    'European',
  ];
  static const _roles = ['Bride', 'Groom', 'Family', 'Guest'];
  static const _palettes = [
    'Royal blue',
    'Blue & violet',
    'Ivory & gold',
    'Emerald & gold',
    'Ruby & gold',
  ];
  static const _events = [
    'Mehendi',
    'Pre-wedding shoot',
    'Reception',
    'Wedding ceremony',
    'After-party',
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 112),
          children: [
            Text(
              'Wardrobe planner',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
            ),
            const SizedBox(height: 6),
            Text(
              'Build your celebration edit',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            GlassContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _SectionTitle('Celebration'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _cultures.map((culture) {
                      final selected = _culture == culture;
                      return ChoiceChip(
                        label: Text(culture),
                        selected: selected,
                        onSelected: (_) => setState(() => _culture = culture),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const _SectionTitle('Attending as'),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _roles.map((role) {
                      final selected = _role == role;
                      return ChoiceChip(
                        label: Text(role),
                        selected: selected,
                        onSelected: (_) => setState(() => _role = role),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const _SectionTitle('Colour direction'),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: _palette,
                    decoration: const InputDecoration(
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
                    onChanged: (value) {
                      if (value != null) setState(() => _palette = value);
                    },
                  ),
                  const SizedBox(height: 18),
                  const _SectionTitle('Events'),
                  const SizedBox(height: 8),
                  for (final event in _events)
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _selected.contains(event),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(event),
                      onChanged: (value) {
                        setState(() {
                          if (value == true) {
                            _selected.add(event);
                          } else {
                            _selected.remove(event);
                          }
                        });
                      },
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Planner saved · $_role · ${_selected.length} looks',
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.favorite_border_rounded),
                      label: const Text('Save wardrobe plan'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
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
                          'Suggested direction',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$_culture · $_role · $_palette',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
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
