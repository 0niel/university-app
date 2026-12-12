part of 'mini_apps_catalog.dart';

class _RecentMiniApps extends StatelessWidget {
  const _RecentMiniApps({required this.apps, required this.onOpen});

  final List<MiniApp> apps;
  final ValueChanged<MiniApp> onOpen;

  static const double iconSize = AppControlSize.buttonLarge;
  static const int labelLines = 2;
  static const double gap = AppSpacing.md;
  static const EdgeInsets insets = EdgeInsets.symmetric(
    horizontal: AppSpacing.screen,
  );

  static double labelHeight(BuildContext context) {
    final style = AppText.compact;
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize!);
    return (size * style.height!).ceilToDouble() * labelLines;
  }

  static double tileWidth(BuildContext context, double width) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final columns = ((width + gap) / (96 * scale + gap)).floor().clamp(1, 5);
    return (width - gap * (columns - 1)) / columns;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = tileWidth(
        context,
        constraints.maxWidth - insets.horizontal,
      );
      return AppHorizontalScrollView(
        key: const ValueKey('mini-apps-recents'),
        padding: insets,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: gap,
          children: [
            for (final app in apps)
              SizedBox(
                width: width,
                child: _RecentMiniApp(
                  app: app,
                  onOpen: () => onOpen(app),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _RecentMiniApp extends StatelessWidget {
  const _RecentMiniApp({required this.app, required this.onOpen});

  final MiniApp app;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return AppPressable(
      key: ValueKey('recent-${app.id}'),
      semanticsLabel:
          '${app.name}, '
          '${l10n.miniAppsStatsRating}: ${MiniAppCardMeta.rating(app)}, '
          '${l10n.miniAppsLaunches(app.launchCount)}',
      semanticsButton: true,
      haptics: true,
      onTap: onOpen,
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.md,
        ),
        radius: AppRadius.lg,
        child: Column(
          children: [
            MiniAppIconTile(
              emoji: app.iconEmoji,
              iconUrl: app.iconUrl,
              accent: MiniAppIconTile.resolveAccent(
                app.accentColor,
                fallback: colors.accent,
              ),
              size: _RecentMiniApps.iconSize,
            ),
            const SizedBox(height: AppSpacing.sm),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: _RecentMiniApps.labelHeight(context),
              ),
              child: Text(
                app.name,
                maxLines: _RecentMiniApps.labelLines,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.compact.copyWith(color: colors.ink),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            MiniAppCardMeta(app: app, stacked: true),
          ],
        ),
      ),
    );
  }
}
