part of 'mini_apps_catalog.dart';

class _CatalogFeaturedApp extends StatelessWidget {
  const _CatalogFeaturedApp({
    required this.app,
    required this.onOpen,
    required this.onActions,
    super.key,
  });

  final MiniApp app;
  final VoidCallback onOpen;
  final VoidCallback onActions;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = MiniAppIconTile.resolveAccent(
      app.accentColor,
      fallback: colors.accent,
    );
    final tint = Color.alphaBlend(
      accent.withValues(alpha: colors.isDark ? .09 : .06),
      colors.surface,
    );
    final description = app.description.trim();
    final largeText = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final category = miniAppCategoryLabel(context, app.category);
    final caption = '${context.l10n.miniAppsFeaturedPick} · $category';
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        0,
      ),
      child: _CatalogContextActions(
        onActions: onActions,
        child: AppCard(
          color: tint,
          onTap: onOpen,
          onLongPress: onActions,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: MiniAppIconTile(
                      emoji: app.iconEmoji,
                      iconUrl: app.iconUrl,
                      accent: accent,
                      size: _CatalogAppPages.iconSize,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          caption,
                          style: AppText.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          app.name,
                          style: AppText.sectionSmall.copyWith(
                            color: colors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AppLineIconWidget(
                    AppLineIcon.chevronR,
                    size: AppIconSize.sm,
                    color: colors.muted,
                  ),
                ],
              ),
              if (description.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  description,
                  maxLines: largeText ? null : 2,
                  overflow: largeText
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                  style: AppText.subtext.copyWith(color: colors.muted),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              MiniAppCardMeta(app: app),
            ],
          ),
        ),
      ),
    );
  }
}
