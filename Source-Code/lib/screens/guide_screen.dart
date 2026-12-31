import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/glass_widgets.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  static const _bookmarksKey = 'attirra_culture_bookmarks';
  static const _regions = [
    'All',
    'South Asia',
    'East Asia',
    'West Africa',
    'Europe',
  ];
  static const _attire = [
    _AttireEntry(
      id: 'indian-lehenga',
      culture: 'Indian · South Asia',
      region: 'South Asia',
      name: 'Lehenga choli',
      description: 'A skirt, fitted blouse, and dupatta ensemble. Silhouette and styling vary across regions, families, and ceremonies.',
      icon: Icons.checkroom_rounded,
      keywords: 'bridal wedding skirt blouse dupatta',
    ),
    _AttireEntry(
      id: 'indian-sari',
      culture: 'Indian · South Asia',
      region: 'South Asia',
      name: 'Sari',
      description: 'A draped garment with many regional textiles and draping traditions. Ask family or community members about the occasion.',
      icon: Icons.dry_cleaning_outlined,
      keywords: 'bridal wedding silk drape saree',
    ),
    _AttireEntry(
      id: 'south-asian-sharara',
      culture: 'South Asian',
      region: 'South Asia',
      name: 'Sharara or gharara',
      description: 'Flared trousers styled with a tunic and dupatta; details and names differ by region and family tradition.',
      icon: Icons.checkroom_outlined,
      keywords: 'wedding festive trousers tunic',
    ),
    _AttireEntry(
      id: 'japan-uchikake',
      culture: 'Japanese · East Asia',
      region: 'East Asia',
      name: 'Uchikake',
      description: 'A formal kimono worn as an outer robe in some traditional bridal ensembles, often featuring elaborate decoration.',
      icon: Icons.dry_cleaning_rounded,
      keywords: 'bridal kimono japanese wedding',
    ),
    _AttireEntry(
      id: 'korea-hanbok',
      culture: 'Korean · East Asia',
      region: 'East Asia',
      name: 'Hanbok',
      description: 'Traditional Korean clothing recognized by its graceful lines. Wedding styling can include ceremonial garments and accessories.',
      icon: Icons.checkroom_rounded,
      keywords: 'bridal korean wedding traditional',
    ),
    _AttireEntry(
      id: 'ghana-kente',
      culture: 'Ghanaian · West Africa',
      region: 'West Africa',
      name: 'Kente cloth',
      description: 'A woven cloth with varied patterns and meanings. Learn the context of a design from its maker or the wearer’s community.',
      icon: Icons.palette_outlined,
      keywords: 'ghana fabric wedding woven textile',
    ),
    _AttireEntry(
      id: 'nigeria-agbada',
      culture: 'Nigerian · West Africa',
      region: 'West Africa',
      name: 'Agbada',
      description: 'A flowing robe worn for formal occasions in several West African communities, with regional variations in cut and detail.',
      icon: Icons.checkroom_outlined,
      keywords: 'nigeria formal robe wedding',
    ),
    _AttireEntry(
      id: 'nigeria-aso-ebi',
      culture: 'Nigerian · West Africa',
      region: 'West Africa',
      name: 'Aso ebi',
      description: 'Coordinated celebratory dress chosen by a group. Fabric, colour, and styling are set by the hosts and community.',
      icon: Icons.groups_2_outlined,
      keywords: 'nigeria coordinated family wedding',
    ),
    _AttireEntry(
      id: 'europe-formal',
      culture: 'European formalwear',
      region: 'Europe',
      name: 'Ceremony formalwear',
      description: 'Gowns, suits, and regional heritage dress all appear at European weddings; the couple’s customs guide the choice.',
      icon: Icons.dry_cleaning_outlined,
      keywords: 'gown suit heritage wedding formal',
    ),
  ];

  final _searchController = TextEditingController();
  Set<String> _bookmarks = {};
  String _selectedRegion = 'All';
  bool _savedOnly = false;
  bool _bookmarksLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadBookmarks() async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getStringList(_bookmarksKey) ?? [];
    if (mounted) {
      setState(() {
        _bookmarks = stored.toSet();
        _bookmarksLoaded = true;
      });
    }
  }

  Future<void> _toggleBookmark(String id) async {
    final previous = _bookmarks;
    final updated = Set<String>.from(previous);
    if (!updated.add(id)) updated.remove(id);
    setState(() => _bookmarks = updated);

    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setStringList(
      _bookmarksKey,
      updated.toList()..sort(),
    );
    if (!saved && mounted) {
      setState(() => _bookmarks = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save this bookmark.')),
      );
    }
  }

  List<_AttireEntry> get _filteredAttire {
    final query = _searchController.text.trim().toLowerCase();
    return _attire.where((entry) {
      final matchesRegion =
          _selectedRegion == 'All' || entry.region == _selectedRegion;
      final searchable =
          '${entry.culture} ${entry.name} ${entry.description} ${entry.keywords}'
              .toLowerCase();
      final matchesSearch = query.isEmpty || searchable.contains(query);
      final matchesBookmarks = !_savedOnly || _bookmarks.contains(entry.id);
      return matchesRegion && matchesSearch && matchesBookmarks;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;
    final results = _filteredAttire;
    final colors = Theme.of(context).colorScheme;

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 112),
          children: [
            Text(
              'Explore culture',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
            ),
            const SizedBox(height: 6),
            Text(
              'Discover attire with respect for its roots.',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            TextField(
              key: const Key('culture-search'),
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search attire, culture, or occasion',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final region in _regions) ...[
                    ChoiceChip(
                      key: Key(
                        'culture-filter-${region.toLowerCase().replaceAll(' ', '-')}',
                      ),
                      label: Text(region),
                      selected: _selectedRegion == region,
                      onSelected: (_) =>
                          setState(() => _selectedRegion = region),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                FilterChip(
                  key: const Key('saved-only-filter'),
                  selected: _savedOnly,
                  avatar: Icon(
                    _savedOnly
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    size: 18,
                  ),
                  label: Text('Bookmarks (${_bookmarks.length})'),
                  onSelected: (value) => setState(() => _savedOnly = value),
                ),
                const Spacer(),
                Text(
                  '${results.length} ${results.length == 1 ? 'look' : 'looks'}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (!_bookmarksLoaded)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (results.isEmpty)
              GlassContainer(
                radius: 20,
                child: Column(
                  children: [
                    Icon(
                      _savedOnly
                          ? Icons.bookmark_border_rounded
                          : Icons.search_off_rounded,
                      color: colors.primary,
                      size: 30,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _savedOnly
                          ? 'No bookmarked attire yet'
                          : 'No matching attire found',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _savedOnly
                          ? 'Save a look to find it here.'
                          : 'Try another search or region.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              )
            else
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 560 ? 2 : 1;
                  return GridView.builder(
                    key: const Key('culture-results'),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: results.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 260,
                    ),
                    itemBuilder: (context, index) {
                      final entry = results[index];
                      return _AttireCard(
                        entry: entry,
                        isBookmarked: _bookmarks.contains(entry.id),
                        onBookmark: () => _toggleBookmark(entry.id),
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _AttireEntry {
  const _AttireEntry({
    required this.id,
    required this.culture,
    required this.region,
    required this.name,
    required this.description,
    required this.icon,
    required this.keywords,
  });

  final String id;
  final String culture;
  final String region;
  final String name;
  final String description;
  final IconData icon;
  final String keywords;
}

class _AttireCard extends StatelessWidget {
  const _AttireCard({
    required this.entry,
    required this.isBookmarked,
    required this.onBookmark,
  });

  final _AttireEntry entry;
  final bool isBookmarked;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassContainer(
      radius: 22,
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
                child: Icon(entry.icon, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  entry.culture,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                key: Key('bookmark-${entry.id}'),
                tooltip: isBookmarked ? 'Remove bookmark' : 'Bookmark attire',
                onPressed: onBookmark,
                color: colors.primary,
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            entry.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 7),
          Expanded(
            child: Text(
              entry.description,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.onSurfaceVariant, height: 1.4),
            ),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                entry.region,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
