import 'package:material_ui/material_ui.dart';

import '../models/outfit_look.dart';
import '../services/outfit_builder_service.dart';
import '../widgets/glass_widgets.dart';

class OutfitBuilderScreen extends StatefulWidget {
  const OutfitBuilderScreen({super.key});

  @override
  State<OutfitBuilderScreen> createState() => _OutfitBuilderScreenState();
}

class _OutfitBuilderScreenState extends State<OutfitBuilderScreen> {
  final _service = OutfitBuilderService();
  String _attire = 'Lehenga choli';
  String _jewellery = 'Kundan set';
  String _footwear = 'Traditional juttis';
  String _accessories = 'Clutch';
  OutfitLook? _savedLook;
  bool _loading = true;
  bool _saving = false;

  static const _attireOptions = [
    'Lehenga choli',
    'Sari',
    'Sherwani',
    'Sharara / gharara',
    'Hanbok',
    'Uchikake',
    'Agbada',
    'Aso ebi',
    'Custom attire',
  ];
  static const _jewelleryOptions = [
    'Kundan set',
    'Gold choker',
    'Pearl jewellery',
    'Beaded jewellery',
    'Minimal studs',
    'No jewellery',
  ];
  static const _footwearOptions = [
    'Traditional juttis',
    'Embellished heels',
    'Kolhapuri sandals',
    'Formal loafers',
    'Comfortable flats',
  ];
  static const _accessoryOptions = [
    'Clutch',
    'Dupatta / stole',
    'Hair ornament',
    'Traditional bangles',
    'Pocket square',
    'No extra accessories',
  ];

  @override
  void initState() {
    super.initState();
    _loadLook();
  }

  Future<void> _loadLook() async {
    final look = await _service.load();
    if (!mounted) return;
    setState(() {
      if (look != null) {
        _attire = look.attire;
        _jewellery = look.jewellery;
        _footwear = look.footwear;
        _accessories = look.accessories;
        _savedLook = look;
      }
      _loading = false;
    });
  }

  Future<void> _saveLook() async {
    final look = OutfitLook(
      attire: _attire,
      jewellery: _jewellery,
      footwear: _footwear,
      accessories: _accessories,
    );
    setState(() => _saving = true);
    try {
      await _service.save(look);
      if (mounted) {
        setState(() => _savedLook = look);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Outfit saved on this device.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;

    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: EdgeInsets.fromLTRB(horizontal, 12, horizontal, 32),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.arrow_back_rounded),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Outfit builder',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                ),
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.only(left: 12, bottom: 18),
                      child: Text(
                        'Bring your celebration look together, one detail at a time.',
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: colors.onSurfaceVariant),
                      ),
                    ),
                    GlassContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _BuilderSectionTitle(
                            'Attire',
                            icon: Icons.checkroom_outlined,
                          ),
                          const SizedBox(height: 8),
                          _OutfitPicker(
                            key: const Key('outfit-attire'),
                            value: _attire,
                            options: _attireOptions,
                            label: 'Choose attire',
                            onChanged: (value) =>
                                setState(() => _attire = value),
                          ),
                          const SizedBox(height: 18),
                          const _BuilderSectionTitle(
                            'Jewellery',
                            icon: Icons.diamond_outlined,
                          ),
                          const SizedBox(height: 8),
                          _OutfitPicker(
                            key: const Key('outfit-jewellery'),
                            value: _jewellery,
                            options: _jewelleryOptions,
                            label: 'Choose jewellery',
                            onChanged: (value) =>
                                setState(() => _jewellery = value),
                          ),
                          const SizedBox(height: 18),
                          const _BuilderSectionTitle(
                            'Footwear',
                            icon: Icons.directions_walk,
                          ),
                          const SizedBox(height: 8),
                          _OutfitPicker(
                            key: const Key('outfit-footwear'),
                            value: _footwear,
                            options: _footwearOptions,
                            label: 'Choose footwear',
                            onChanged: (value) =>
                                setState(() => _footwear = value),
                          ),
                          const SizedBox(height: 18),
                          const _BuilderSectionTitle(
                            'Accessories',
                            icon: Icons.auto_awesome_outlined,
                          ),
                          const SizedBox(height: 8),
                          _OutfitPicker(
                            key: const Key('outfit-accessories'),
                            value: _accessories,
                            options: _accessoryOptions,
                            label: 'Choose accessories',
                            onChanged: (value) =>
                                setState(() => _accessories = value),
                          ),
                          const SizedBox(height: 22),
                          Container(
                            key: const Key('outfit-preview'),
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFFEEF2FF), Color(0xFFF7F2FF)],
                              ),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: colors.primary.withValues(alpha: 0.12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your assembled look',
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 8),
                                Text('$_attire · $_jewellery'),
                                Text('$_footwear · $_accessories'),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              key: const Key('save-outfit'),
                              onPressed: _saving ? null : _saveLook,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(52),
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
                                  : const Icon(Icons.bookmark_add_outlined),
                              label: Text(
                                _savedLook == null
                                    ? 'Save outfit'
                                    : 'Update outfit',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_savedLook != null) ...[
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          'Your outfit is saved on this device.',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _BuilderSectionTitle extends StatelessWidget {
  const _BuilderSectionTitle(this.label, {required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      children: [
        Icon(icon, size: 20, color: primary),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _OutfitPicker extends StatelessWidget {
  const _OutfitPicker({
    super.key,
    required this.value,
    required this.options,
    required this.label,
    required this.onChanged,
  });

  final String value;
  final List<String> options;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: options
          .map((option) => DropdownMenuItem(value: option, child: Text(option)))
          .toList(),
      onChanged: (option) {
        if (option != null) onChanged(option);
      },
    );
  }
}
