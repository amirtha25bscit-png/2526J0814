import 'package:material_ui/material_ui.dart';

import 'glass_widgets.dart';

enum AppStateKind { loading, empty, error, success }

class AppStatePanel extends StatelessWidget {
  const AppStatePanel({
    super.key,
    required this.kind,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.compact = false,
  });

  final AppStateKind kind;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final statusColor = kind == AppStateKind.error
        ? colors.error
        : colors.primary;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: GlassContainer(
        key: ValueKey('${kind.name}:$title:$message'),
        padding: EdgeInsets.all(compact ? 14 : 22),
        radius: compact ? 18 : 22,
        child: Semantics(
          liveRegion:
              kind == AppStateKind.error || kind == AppStateKind.success,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (kind == AppStateKind.loading)
                SizedBox(
                  width: compact ? 26 : 34,
                  height: compact ? 26 : 34,
                  child: CircularProgressIndicator(
                    strokeWidth: compact ? 2.5 : 3,
                  ),
                )
              else
                Icon(
                  switch (kind) {
                    AppStateKind.empty => Icons.inbox_outlined,
                    AppStateKind.error => Icons.error_outline_rounded,
                    AppStateKind.success => Icons.check_circle_outline_rounded,
                    AppStateKind.loading => Icons.hourglass_empty_rounded,
                  },
                  size: compact ? 24 : 36,
                  color: statusColor,
                ),
              SizedBox(height: compact ? 8 : 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colors.onSurfaceVariant),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 10),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
