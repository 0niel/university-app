part of 'mini_apps_catalog.dart';

class _CatalogBody extends StatelessWidget {
  const _CatalogBody({
    required this.availableWidth,
    required this.state,
    required this.owned,
    required this.onOpen,
    required this.onActions,
    required this.onCreate,
    required this.onResetFilters,
    required this.onRetry,
    required this.onCategoryChanged,
  });

  final MiniAppsCatalogState state;
  final double availableWidth;
  final List<MiniApp> owned;
  final ValueChanged<MiniApp> onOpen;
  final ValueChanged<MiniApp> onActions;
  final VoidCallback onCreate;
  final VoidCallback onResetFilters;
  final VoidCallback onRetry;
  final ValueChanged<MiniAppCategory?> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasContent = state.apps.isNotEmpty || owned.isNotEmpty;
    final browsing = !state.isSearching && !state.hasFilters;
    final featured = browsing && state.sort == MiniAppSort.popular
        ? state.apps.where((app) => app.isFeatured && !app.isHidden).firstOrNull
        : null;
    final otherApps = featured == null
        ? state.apps
        : state.apps
              .where((app) => app.id != featured.id)
              .toList(growable: false);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: hasContent
              ? const SizedBox.shrink(key: ValueKey('catalog-content'))
              : _statePanel(context),
        ),
        if (featured != null)
          SliverToBoxAdapter(
            child: _CatalogFeaturedApp(
              key: ValueKey('featured-${featured.id}'),
              app: featured,
              onOpen: () => onOpen(featured),
              onActions: () => onActions(featured),
            ),
          ),
        if (featured != null && otherApps.isNotEmpty)
          SliverToBoxAdapter(
            child: _CatalogSectionLabel(
              title: l10n.miniAppsCatalogSection,
              bottomPadding: 0,
            ),
          ),
        if (otherApps.isNotEmpty)
          _CatalogAppPages(
            key: ValueKey((state.query, state.category, state.sort)),
            width: availableWidth,
            apps: otherApps,
            onOpen: onOpen,
            onActions: onActions,
          ),
        if (browsing && state.recents.isNotEmpty)
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _CatalogSectionLabel(title: l10n.miniAppsRecents),
                _RecentMiniApps(apps: state.recents, onOpen: onOpen),
              ],
            ),
          ),
        if (browsing && hasContent)
          _CatalogCategories(onChanged: onCategoryChanged),
        if (owned.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: _CatalogSectionLabel(title: l10n.miniAppsMyApps),
          ),
          _ownedCards(),
        ],
      ],
    );
  }

  Widget _statePanel(BuildContext context) {
    final l10n = context.l10n;
    final panel = switch (state.status) {
      MiniAppsCatalogStatus.initial || MiniAppsCatalogStatus.loading =>
        const _CatalogSkeleton(key: ValueKey('catalog-loading')),
      MiniAppsCatalogStatus.failure => NinjaErrorState(
        key: const ValueKey('catalog-error'),
        title: l10n.loadingError,
        message: l10n.tryAgain,
        retryLabel: l10n.retry,
        onRetry: onRetry,
      ),
      MiniAppsCatalogStatus.populated => NinjaEmptyState(
        key: ValueKey(
          state.hasFilters ? 'catalog-no-results' : 'catalog-empty',
        ),
        icon: AppLineIconWidget(
          state.hasFilters ? AppLineIcon.search : AppLineIcon.grid,
        ),
        title: state.hasFilters
            ? l10n.miniAppsNothingFound
            : l10n.miniAppsEmptyTitle,
        message: state.hasFilters
            ? l10n.miniAppsNothingFoundSubtitle
            : l10n.miniAppsEmptySubtitle,
        actionLabel: state.hasFilters ? l10n.resetFilter : l10n.miniAppsCreate,
        onAction: state.hasFilters ? onResetFilters : onCreate,
        outlinedAction: state.hasFilters,
      ),
    };
    if (panel is _CatalogSkeleton) return panel;
    return Padding(
      key: panel.key,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: panel,
    );
  }

  Widget _ownedCards() {
    final apps = owned;
    final positions = {
      for (var index = 0; index < apps.length; index++)
        ValueKey('owned-${apps[index].id}'): index,
    };
    return SliverList.builder(
      itemCount: apps.length,
      findChildIndexCallback: (key) => positions[key],
      itemBuilder: (context, index) {
        final app = apps[index];
        return Padding(
          key: ValueKey('owned-${app.id}'),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screen,
            0,
            AppSpacing.screen,
            AppSpacing.sm,
          ),
          child: MiniAppCard(
            app: app,
            showStatus: true,
            onTap: () => onOpen(app),
            onLongPress: () => onActions(app),
          ),
        );
      },
    );
  }
}

abstract final class _CatalogLayout {
  static bool compactHeight(BuildContext context) =>
      MediaQuery.heightOf(context) < 500;

  static double bottomInset(BuildContext context) =>
      ninjaBottomInset(context) + AppSpacing.xxlg;
}
