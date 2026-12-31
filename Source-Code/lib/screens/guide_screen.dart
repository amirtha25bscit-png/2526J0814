import 'package:material_ui/material_ui.dart';

import '../widgets/glass_widgets.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width > 700 ? (width - 720) / 2 : 20.0;
    const traditions = [
      (
        Icons.spa_outlined,
        'Indian',
        'Lehengas, saris, sherwanis, and jewel-toned fabrics',
      ),
      (
        Icons.local_florist_outlined,
        'East Asian',
        'Qipaos, hanboks, kimonos, and ceremonial symbolism',
      ),
      (
        Icons.diversity_2_outlined,
        'African',
        'Kente, Ankara, Aso Ebi, and coordinated family colour',
      ),
      (
        Icons.castle_outlined,
        'European',
        'Formal suits, ball gowns, and heritage accessories',
      ),
    ];

    return AppBackground(
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, 18, horizontal, 112),
          children: [
            Text(
              'Culture guide',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -0.8),
            ),
            const SizedBox(height: 6),
            Text(
              'Celebrate tradition with informed choices',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            for (final tradition in traditions) ...[
              GlassContainer(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        tradition.$1,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tradition.$2,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            tradition.$3,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                  height: 1.35,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}
