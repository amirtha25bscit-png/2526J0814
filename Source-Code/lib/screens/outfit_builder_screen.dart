import 'package:material_ui/material_ui.dart';

import '../models/outfit_look.dart';
import '../services/outfit_builder_service.dart';
import '../widgets/glass_widgets.dart';

enum _PaletteStyle { traditional, modern }

class _ColorRecommendation {
  const _ColorRecommendation({
    required this.id,
    required this.name,
    required this.style,
    required this.description,
    required this.colors,
  });

  final String id;
  final String name;
  final _PaletteStyle style;
  final String description;
  final List<Color> colors;
}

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
  String _selectedPaletteId = 'ruby-gold';
  String _paletteFilter = 'All';
  Set<String> _favoritePaletteIds = {};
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
  static const _paletteFilters = ['All', 'Traditional', 'Modern', 'Favourites'];
  static const _colorRecommendations = [
    _ColorRecommendation(
      id: 'ruby-gold',
      name: 'Ruby & gold',
      style: _PaletteStyle.traditional,
      description: 'A jewel-tone pairing with warm metallic accents.',
      colors: [Color(0xFF9F1239), Color(0xFFD4A017), Color(0xFFFFF1F2)],
    ),
    _ColorRecommendation(
      id: 'emerald-antique-gold',
      name: 'Emerald & antique gold',
      style: _PaletteStyle.traditional,
      description: 'Deep green balanced with a soft heritage-inspired gold.',
      colors: [Color(0xFF047857), Color(0xFFC9A66B), Color(0xFFF4F0E6)],
    ),
    _ColorRecommendation(
      id: 'indigo-marigold',
      name: 'Indigo & marigold',
      style: _PaletteStyle.traditional,
      description: 'Saturated blue paired with a bright floral accent.',
      colors: [Color(0xFF3730A3), Color(0xFFF59E0B), Color(0xFFFFFBEB)],
    ),
    _ColorRecommendation(
      id: 'ivory-crimson',
      name: 'Ivory & crimson',
      style: _PaletteStyle.traditional,
      description: 'A light neutral anchored by a confident red.',
      colors: [Color(0xFFFFF7ED), Color(0xFFBE123C), Color(0xFFD6BFA5)],
    ),
    _ColorRecommendation(
      id: 'blue-violet-silver',
      name: 'Blue-violet & silver',
      style: _PaletteStyle.modern,
      description: 'Cool jewel tones with a polished silver finish.',
      colors: [Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFFC0C7D1)],
    ),
    _ColorRecommendation(
      id: 'sage-champagne',
      name: 'Sage & champagne',
      style: _PaletteStyle.modern,
      description: 'Muted green and a soft, luminous neutral.',
      colors: [Color(0xFF879B82), Color(0xFFE7D6B2), Color(0xFFFAF8F2)],
    ),
    _ColorRecommendation(
      id: 'terracotta-blush',
      name: 'Terracotta & blush',
      style: _PaletteStyle.modern,
      description: 'Earthy warmth softened by a gentle pink.',
      colors: [Color(0xFFC05C3B), Color(0xFFE8B7B2), Color(0xFFFFF4ED)],
    ),
    _ColorRecommendation(
      id: 'midnight-pearl',
      name: 'Midnight & pearl',
      style: _PaletteStyle.modern,
      description: 'A dramatic dark base with luminous neutral accents.',
      colors: [Color(0xFF172554), Color(0xFFF3F4F6), Color(0xFF9CA3AF)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadLook();
  }

  Future<void> _loadLook() async {
    final look = await _service.load();
    final favorites = await _service.loadFavoritePaletteIds();
    if (!mounted) return;
    setState(() {
      if (look != null) {
        _attire = look.attire;
        _jewellery = look.jewellery;
        _footwear = look.footwear;
        _accessories = look.accessories;
        if (_colorRecommendations.any(
          (recommendation) => recommendation.id == look.paletteId,
        )) {
          _selectedPaletteId = look.paletteId;
        }
        _savedLook = look;
      }
      _favoritePaletteIds = favorites;
      _loading = false;
    });
  }

  Future<void> _togglePaletteFavorite(String paletteId) async {
    final updated = Set<String>.from(_favoritePaletteIds);
    if (!updated.add(paletteId)) updated.remove(paletteId);
    try {
      await _service.saveFavoritePaletteIds(updated);
    } on StateError {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update palette favourites.')),
        );
      }
      return;
    }
    if (mounted) setState(() => _favoritePaletteIds = updated);
  }

  Future<void> _saveLook() async {
    final look = OutfitLook(
      attire: _attire,
      jewellery: _jewellery,
      footwear: _footwear,
      accessories: _accessories,
      paletteId: _selectedPaletteId,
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
    final selectedPalette = _colorRecommendations.firstWhere(
      (recommendation) => recommendation.id == _selectedPaletteId,
    );
    final visiblePalettes = _colorRecommendations.where((recommendation) {
      switch (_paletteFilter) {
        case 'Traditional':
          return recommendation.style == _PaletteStyle.traditional;
        case 'Modern':
          return recommendation.style == _PaletteStyle.modern;
        case 'Favourites':
          return _favoritePaletteIds.contains(recommendation.id);
        default:
          return true;
      }
    });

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
                          const SizedBox(height: 20),
                          const _BuilderSectionTitle(
                            'Colour recommendations',
                            icon: Icons.palette_outlined,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Traditional-inspired and modern pairings. Colour meanings and customs vary by community.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: _paletteFilters.map((filter) {
                              return ChoiceChip(
                                key: Key(
                                  'palette-filter-${filter.toLowerCase()}',
                                ),
                                label: Text(filter),
                                selected: _paletteFilter == filter,
                                onSelected: (_) =>
                                    setState(() => _paletteFilter = filter),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 6),
                          for (final recommendation in visiblePalettes)
                            _PaletteRecommendationCard(
                              key: Key('palette-card-${recommendation.id}'),
                              recommendation: recommendation,
                              selected: _selectedPaletteId == recommendation.id,
                              isFavorite: _favoritePaletteIds.contains(
                                recommendation.id,
                              ),
                              onSelect: () => setState(
                                () => _selectedPaletteId = recommendation.id,
                              ),
                              onFavorite: () =>
                                  _togglePaletteFavorite(recommendation.id),
                            ),
                          if (visiblePalettes.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'No favourite palettes yet. Tap the heart on a palette to save it here.',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ),
                          const SizedBox(height: 22),
                          Container(
                            key: const Key('outfit-preview'),
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  colors.primaryContainer.withValues(
                                    alpha: 0.62,
                                  ),
                                  colors.tertiaryContainer.withValues(
                                    alpha: 0.38,
                                  ),
                                ],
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
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    for (final swatch
                                        in selectedPalette.colors) ...[
                                      CircleAvatar(
                                        radius: 8,
                                        backgroundColor: swatch,
                                      ),
                                      const SizedBox(width: 5),
                                    ],
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(selectedPalette.name)),
                                  ],
                                ),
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

class _PaletteRecommendationCard extends StatelessWidget {
  const _PaletteRecommendationCard({
    super.key,
    required this.recommendation,
    required this.selected,
    required this.isFavorite,
    required this.onSelect,
    required this.onFavorite,
  });

  final _ColorRecommendation recommendation;
  final bool selected;
  final bool isFavorite;
  final VoidCallback onSelect;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final styleName = recommendation.style == _PaletteStyle.traditional
        ? 'Traditional-inspired'
        : 'Modern';
    return Container(
      key: Key('recommendation-${recommendation.id}'),
      margin: const EdgeInsets.only(top: 7),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 1.5 : 0.8,
        ),
      ),
      child: InkWell(
        onTap: onSelect,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 4, 9),
          child: Row(
            children: [
              Column(
                children: [
                  for (final swatch in recommendation.colors) ...[
                    CircleAvatar(radius: 7, backgroundColor: swatch),
                    const SizedBox(height: 3),
                  ],
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recommendation.name,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$styleName · ${recommendation.description}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: Key('favorite-palette-${recommendation.id}'),
                tooltip: isFavorite
                    ? 'Remove favourite palette'
                    : 'Favourite palette',
                onPressed: onFavorite,
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? colors.primary : colors.onSurfaceVariant,
                ),
              ),
              if (selected)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Icon(Icons.check_circle, color: colors.primary),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
