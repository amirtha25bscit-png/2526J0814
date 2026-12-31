import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../widgets/app_state_panel.dart';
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
      textiles: [
        'Silk and brocade are used in many formal designs.',
        'Velvet, georgette, organza, and embroidered fabrics are also options.',
      ],
      colourNotes: [
        'Red, maroon, gold, and jewel tones appear in some wedding palettes.',
        'The couple and family may have their own colour preferences.',
      ],
      etiquette: 'Ask the couple or hosts about ceremony-specific dress and coverage. Avoid treating one regional style as universal.',
    ),
    _AttireEntry(
      id: 'indian-sari',
      culture: 'Indian · South Asia',
      region: 'South Asia',
      name: 'Sari',
      description: 'A draped garment with many regional textiles and draping traditions. Ask family or community members about the occasion.',
      icon: Icons.dry_cleaning_outlined,
      keywords: 'bridal wedding silk drape saree',
      textiles: [
        'Silk, cotton, and handloom textiles are used across different regions.',
        'Weave, border, and drape conventions vary; ask about the specific tradition.',
      ],
      colourNotes: [
        'Ceremony palettes vary by region, family, and personal choice.',
        'Check with hosts before matching the couple’s chosen colours.',
      ],
      etiquette: 'If you are unfamiliar with the expected drape or accessories, ask a family member or stylist for guidance.',
    ),
    _AttireEntry(
      id: 'south-asian-sharara',
      culture: 'South Asian',
      region: 'South Asia',
      name: 'Sharara or gharara',
      description: 'Flared trousers styled with a tunic and dupatta; details and names differ by region and family tradition.',
      icon: Icons.checkroom_outlined,
      keywords: 'wedding festive trousers tunic',
      textiles: [
        'Silk, chiffon, organza, and embroidered fabrics are examples.',
        'Construction and embellishment can differ between sharara and gharara styles.',
      ],
      colourNotes: [
        'Festive jewel tones and metallic accents are among many possible choices.',
        'Follow the couple’s palette or the host’s dress guidance.',
      ],
      etiquette: 'Confirm the event’s formality and styling expectations with the hosts; terminology and customs differ by family.',
    ),
    _AttireEntry(
      id: 'japan-uchikake',
      culture: 'Japanese · East Asia',
      region: 'East Asia',
      name: 'Uchikake',
      description: 'A formal kimono worn as an outer robe in some traditional bridal ensembles, often featuring elaborate decoration.',
      icon: Icons.dry_cleaning_rounded,
      keywords: 'bridal kimono japanese wedding',
      textiles: [
        'Silk and richly woven brocade are used for formal examples.',
        'Motifs and techniques may have specific craft or family context.',
      ],
      colourNotes: [
        'Red, white, and gold appear in some bridal ensembles.',
        'Colour choices and meanings depend on the ceremony and family.',
      ],
      etiquette: 'Traditional garments can be ceremony-specific. Ask the couple or a knowledgeable dresser before selecting or wearing one.',
    ),
    _AttireEntry(
      id: 'korea-hanbok',
      culture: 'Korean · East Asia',
      region: 'East Asia',
      name: 'Hanbok',
      description: 'Traditional Korean clothing recognized by its graceful lines. Wedding styling can include ceremonial garments and accessories.',
      icon: Icons.checkroom_rounded,
      keywords: 'bridal korean wedding traditional',
      textiles: [
        'Silk and ramie are examples used in traditional garments.',
        'Fabric weight and finish are chosen for the season and occasion.',
      ],
      colourNotes: [
        'Ceremonial ensembles may use vivid contrasting colours.',
        'Modern palettes and family preferences vary; ask before coordinating.',
      ],
      etiquette: 'Some garments and accessories are associated with particular wedding roles or rites. Follow the couple’s guidance.',
    ),
    _AttireEntry(
      id: 'ghana-kente',
      culture: 'Ghanaian · West Africa',
      region: 'West Africa',
      name: 'Kente cloth',
      description: 'A woven cloth with varied patterns and meanings. Learn the context of a design from its maker or the wearer’s community.',
      icon: Icons.palette_outlined,
      keywords: 'ghana fabric wedding woven textile',
      textiles: [
        'Kente is made by weaving narrow strips into a larger cloth.',
        'Fibres and weaving practices vary by maker and cloth.',
      ],
      colourNotes: [
        'Colour and pattern can carry context-specific meanings.',
        'Ask the weaver or wearer about a particular design rather than relying on generic colour charts.',
      ],
      etiquette: 'Credit the maker and learn the cloth’s context. Do not assume every pattern is ceremonial or interchangeable.',
    ),
    _AttireEntry(
      id: 'nigeria-agbada',
      culture: 'Nigerian · West Africa',
      region: 'West Africa',
      name: 'Agbada',
      description: 'A flowing robe worn for formal occasions in several West African communities, with regional variations in cut and detail.',
      icon: Icons.checkroom_outlined,
      keywords: 'nigeria formal robe wedding',
      textiles: [
        'Aso oke, cotton, and other woven or embroidered fabrics are used.',
        'Cut, embroidery, and accompanying garments differ by region and wearer.',
      ],
      colourNotes: [
        'The host’s palette may guide fabric and embroidery choices.',
        'Ask whether guests or family groups are coordinating colours.',
      ],
      etiquette: 'Check the event dress code and how the garment is traditionally styled for the wearer’s community.',
    ),
    _AttireEntry(
      id: 'nigeria-aso-ebi',
      culture: 'Nigerian · West Africa',
      region: 'West Africa',
      name: 'Aso ebi',
      description: 'Coordinated celebratory dress chosen by a group. Fabric, colour, and styling are set by the hosts and community.',
      icon: Icons.groups_2_outlined,
      keywords: 'nigeria coordinated family wedding',
      textiles: [
        'Hosts may select a shared fabric, such as lace or aso oke.',
        'Fabric selection and tailoring arrangements are event-specific.',
      ],
      colourNotes: [
        'Use the exact colour and fabric guidance provided by the hosts.',
        'If no group palette is announced, ask before purchasing coordinated attire.',
      ],
      etiquette: 'Participation is usually arranged with the hosts. Confirm cost, timing, and dress expectations before ordering.',
    ),
    _AttireEntry(
      id: 'europe-formal',
      culture: 'European formalwear',
      region: 'Europe',
      name: 'Ceremony formalwear',
      description: 'Gowns, suits, and regional heritage dress all appear at European weddings; the couple’s customs guide the choice.',
      icon: Icons.dry_cleaning_outlined,
      keywords: 'gown suit heritage wedding formal',
      textiles: [
        'Silk, satin, lace, wool, and linen are common formalwear options.',
        'Choose fabric weight and formality for the season and venue.',
      ],
      colourNotes: [
        'Follow the invitation dress code and the couple’s preferences.',
        'Ask before wearing a colour that may be reserved for the wedding party.',
      ],
      etiquette: 'Dress customs differ between countries and families. Use the invitation as a guide and ask the couple if unsure.',
    ),
  ];

  final _searchController = TextEditingController();
  Set<String> _bookmarks = {};
  String _selectedRegion = 'All';
  bool _savedOnly = false;
  bool _bookmarksLoaded = false;
  Object? _loadError;
  Object? _bookmarkError;
  String? _bookmarkSuccess;
  bool _savingBookmark = false;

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
    if (mounted && _bookmarksLoaded) {
      setState(() {
        _bookmarksLoaded = false;
        _loadError = null;
      });
    }
    try {
      final preferences = await SharedPreferences.getInstance();
      final stored = preferences.getStringList(_bookmarksKey) ?? [];
      if (mounted) {
        setState(() {
          _bookmarks = stored.toSet();
          _bookmarksLoaded = true;
          _loadError = null;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _bookmarksLoaded = true;
          _loadError = error;
        });
      }
    }
  }

  Future<void> _toggleBookmark(String id) async {
    final previous = _bookmarks;
    final updated = Set<String>.from(previous);
    if (!updated.add(id)) updated.remove(id);
    setState(() {
      _bookmarks = updated;
      _bookmarkError = null;
      _bookmarkSuccess = null;
      _savingBookmark = true;
    });

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setStringList(
        _bookmarksKey,
        updated.toList()..sort(),
      );
      if (!saved) throw StateError('Could not save this bookmark.');
      if (mounted) {
        setState(() {
          _bookmarkSuccess = updated.contains(id)
              ? 'Bookmark saved.'
              : 'Bookmark removed.';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _bookmarks = previous;
          _bookmarkError = error;
        });
      }
    } finally {
      if (mounted) setState(() => _savingBookmark = false);
    }
  }

  Future<void> _showDetails(_AttireEntry entry) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => _CultureDetailsSheet(entry: entry),
    );
  }

  List<_AttireEntry> get _filteredAttire {
    final query = _searchController.text.trim().toLowerCase();
    return _attire.where((entry) {
      final matchesRegion =
          _selectedRegion == 'All' || entry.region == _selectedRegion;
      final searchable = [
        entry.culture,
        entry.name,
        entry.description,
        entry.keywords,
        ...entry.textiles,
        ...entry.colourNotes,
        entry.etiquette,
      ].join(' ').toLowerCase();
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
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: !_bookmarksLoaded
                  ? const AppStatePanel(
                      key: ValueKey('culture-loading'),
                      kind: AppStateKind.loading,
                      title: 'Loading bookmarks',
                      message: 'Getting your saved attire.',
                    )
                  : _loadError != null
                  ? AppStatePanel(
                      key: const ValueKey('culture-error'),
                      kind: AppStateKind.error,
                      title: 'Could not load bookmarks',
                      message: _loadError.toString(),
                      actionLabel: 'Try again',
                      onAction: _loadBookmarks,
                    )
                  : Column(
                      key: const ValueKey('culture-content'),
                      children: [
                        if (_savingBookmark)
                          const AppStatePanel(
                            kind: AppStateKind.loading,
                            title: 'Saving bookmark',
                            message: 'Updating your saved attire.',
                            compact: true,
                          )
                        else if (_bookmarkError != null)
                          AppStatePanel(
                            kind: AppStateKind.error,
                            title: 'Bookmark not saved',
                            message: _bookmarkError.toString(),
                            actionLabel: 'Dismiss',
                            onAction: () =>
                                setState(() => _bookmarkError = null),
                            compact: true,
                          )
                        else if (_bookmarkSuccess != null)
                          AppStatePanel(
                            kind: AppStateKind.success,
                            title: 'Updated',
                            message: _bookmarkSuccess!,
                            compact: true,
                          ),
                        if (results.isEmpty)
                          AppStatePanel(
                            kind: AppStateKind.empty,
                            title: _savedOnly
                                ? 'No bookmarked attire yet'
                                : 'No matching attire found',
                            message: _savedOnly
                                ? 'Save a look to find it here.'
                                : 'Try another search or region.',
                            actionLabel:
                                _savedOnly || _searchController.text.isEmpty
                                ? null
                                : 'Clear search',
                            onAction:
                                _savedOnly || _searchController.text.isEmpty
                                ? null
                                : () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                          )
                        else
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = constraints.maxWidth > 560
                                  ? 2
                                  : 1;
                              return GridView.builder(
                                key: const Key('culture-results'),
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: results.length,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: columns,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 12,
                                      mainAxisExtent: 260,
                                    ),
                                itemBuilder: (context, index) {
                                  final entry = results[index];
                                  return _AttireCard(
                                    key: Key('culture-entry-${entry.id}'),
                                    entry: entry,
                                    isBookmarked: _bookmarks.contains(entry.id),
                                    onBookmark: () => _toggleBookmark(entry.id),
                                    onOpen: () => _showDetails(entry),
                                  );
                                },
                              );
                            },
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

class _AttireEntry {
  const _AttireEntry({
    required this.id,
    required this.culture,
    required this.region,
    required this.name,
    required this.description,
    required this.icon,
    required this.keywords,
    required this.textiles,
    required this.colourNotes,
    required this.etiquette,
  });

  final String id;
  final String culture;
  final String region;
  final String name;
  final String description;
  final IconData icon;
  final String keywords;
  final List<String> textiles;
  final List<String> colourNotes;
  final String etiquette;
}

class _AttireCard extends StatelessWidget {
  const _AttireCard({
    super.key,
    required this.entry,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onOpen,
  });

  final _AttireEntry entry;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(22),
        child: GlassContainer(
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
                    tooltip: isBookmarked
                        ? 'Remove bookmark'
                        : 'Bookmark attire',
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
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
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
        ),
      ),
    );
  }
}

class _CultureDetailsSheet extends StatelessWidget {
  const _CultureDetailsSheet({required this.entry});

  final _AttireEntry entry;

  @override
  Widget build(BuildContext context) {
    final horizontal = MediaQuery.sizeOf(context).width > 700 ? 32.0 : 20.0;
    return FractionallySizedBox(
      heightFactor: 0.88,
      child: AppBackground(
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 8, horizontal, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Cultural details',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    IconButton(
                      key: const Key('close-culture-details'),
                      tooltip: 'Close details',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(horizontal, 0, horizontal, 28),
                  children: [
                    GlassContainer(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.culture,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.name,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.description,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(height: 1.45),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _DetailSection(
                      icon: Icons.texture_outlined,
                      title: 'Textiles & craft',
                      details: entry.textiles,
                    ),
                    const SizedBox(height: 10),
                    _DetailSection(
                      icon: Icons.palette_outlined,
                      title: 'Colour direction',
                      details: entry.colourNotes,
                    ),
                    const SizedBox(height: 10),
                    _DetailSection(
                      icon: Icons.handshake_outlined,
                      title: 'Etiquette',
                      details: [entry.etiquette],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Traditions vary between regions, families, and individuals. Treat these notes as a starting point and ask the couple or community for guidance.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.icon,
    required this.title,
    required this.details,
  });

  final IconData icon;
  final String title;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassContainer(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: colors.primary),
              const SizedBox(width: 9),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final detail in details) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Icon(Icons.circle, size: 6, color: colors.primary),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      detail,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
