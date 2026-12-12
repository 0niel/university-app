part of 'mini_apps_catalog.dart';

extension _CatalogResults on MiniAppsCatalogState {
  bool get hasFilters => query.isNotEmpty || category != null;

  int resultCount(List<MiniApp> owned) => {
    for (final app in apps) app.id,
    for (final app in owned) app.id,
  }.length;

  List<MiniApp> get visibleOwnedApps {
    if (!hasFilters) return myApps;
    final term = query.toLowerCase();
    return myApps.where((app) {
      final matchesCategory = category == null || app.category == category;
      final matchesQuery =
          term.isEmpty ||
          '${app.name} ${app.description} ${app.slug}'.toLowerCase().contains(
            term,
          );
      return matchesCategory && matchesQuery;
    }).toList();
  }
}

class _CatalogAppPages extends StatelessWidget {
  const _CatalogAppPages({
    required this.width,
    required this.apps,
    required this.onOpen,
    required this.onActions,
    super.key,
  });

  final List<MiniApp> apps;
  final double width;
  final ValueChanged<MiniApp> onOpen;
  final ValueChanged<MiniApp> onActions;

  static const double iconSize = AppControlSize.buttonMedium;

  static int columns(double width, double labelSize) {
    final tileWidth = (width - AppSpacing.screen * 2 - AppSpacing.lg) / 2;
    return tileWidth >= 220 * labelSize / 16 ? 2 : 1;
  }

  static double rowHeight(
    double labelSize, {
    required double descriptionSize,
    required double metricSize,
    bool hasDescription = true,
  }) {
    final titleHeight = (labelSize * AppText.bodyStrong.height!).ceil() * 2;
    final detailHeight = hasDescription
        ? AppSpacing.xxs +
              (descriptionSize * AppText.caption.height!).ceil() * 2
        : 0.0;
    final metricsHeight =
        AppSpacing.xs +
        (metricSize * AppText.captionSmall.height!).ceil() * 3 +
        AppSpacing.xxs;
    return (titleHeight + detailHeight + metricsHeight).clamp(
          iconSize,
          double.infinity,
        ) +
        AppSpacing.actionInset * 2;
  }

  static int rowsPerPage(BuildContext context) =>
      MediaQuery.heightOf(context) < 500 ? 3 : 4;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    Widget entry(int index) => _CatalogAppEntry(
      key: ValueKey('catalog-${apps[index].id}'),
      app: apps[index],
      onOpen: onOpen,
      onActions: onActions,
    );
    const insets = EdgeInsets.symmetric(horizontal: AppSpacing.screen);
    final columnCount = columns(width, scaler.scale(16));
    if (columnCount == 1) {
      return SliverPadding(
        padding: insets,
        sliver: AppSliverListGroup(
          itemCount: apps.length,
          itemBuilder: (_, index) => entry(index),
          dividerIndent: AppSpacing.lg + iconSize + AppSpacing.md,
        ),
      );
    }

    final maxRows = rowsPerPage(context);
    final perPage = maxRows * columnCount;
    final tileWidth = (width - insets.horizontal - AppSpacing.lg) / 2;
    final pages = (apps.length + perPage - 1) ~/ perPage;
    Widget buildPage(BuildContext context, int page) {
      final start = page * perPage;
      final end = (start + perPage).clamp(start, apps.length);
      return Padding(
        padding: insets,
        child: Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.cardGap,
          children: [
            for (var i = start; i < end; i++)
              AppCard(
                width: tileWidth,
                padding: EdgeInsets.zero,
                child: entry(i),
              ),
          ],
        ),
      );
    }

    if (pages == 1) return SliverToBoxAdapter(child: buildPage(context, 0));
    final maxRowHeight = rowHeight(
      scaler.scale(AppText.bodyStrong.fontSize!),
      descriptionSize: scaler.scale(AppText.caption.fontSize!),
      metricSize: scaler.scale(AppText.captionSmall.fontSize!),
      hasDescription: apps.any((app) => app.description.trim().isNotEmpty),
    );
    return SliverToBoxAdapter(
      child: _CatalogPager(
        height: maxRows * maxRowHeight + (maxRows - 1) * AppSpacing.cardGap,
        pages: pages,
        buildPage: buildPage,
      ),
    );
  }
}

class _CatalogPager extends StatefulWidget {
  const _CatalogPager({
    required this.height,
    required this.pages,
    required this.buildPage,
  });

  final double height;
  final int pages;
  final IndexedWidgetBuilder buildPage;

  @override
  State<_CatalogPager> createState() => _CatalogPagerState();
}

class _CatalogPagerState extends State<_CatalogPager> {
  final _controller = PageController(keepPage: false);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showPage(int page) {
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: const Duration(milliseconds: 210),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: widget.height,
        child: PageView.builder(
          key: const ValueKey('catalog-pages'),
          controller: _controller,
          allowImplicitScrolling: true,
          onPageChanged: (index) => setState(() => _page = index),
          itemCount: widget.pages,
          itemBuilder: widget.buildPage,
        ),
      ),
      _CatalogPageDots(
        pages: widget.pages,
        current: _page.clamp(0, widget.pages - 1),
        onSelected: _showPage,
      ),
    ],
  );
}

class _CatalogAppEntry extends StatelessWidget {
  const _CatalogAppEntry({
    required this.app,
    required this.onOpen,
    required this.onActions,
    super.key,
  });

  final MiniApp app;
  final ValueChanged<MiniApp> onOpen;
  final ValueChanged<MiniApp> onActions;

  @override
  Widget build(BuildContext context) {
    void actions() => onActions(app);
    final description = app.description.trim();
    return _CatalogContextActions(
      onActions: actions,
      child: AppListRow(
        title: app.name,
        titleMaxLines: 2,
        subtitle: description.isEmpty ? null : description,
        footer: MiniAppCardMeta(app: app),
        strong: true,
        isFirst: true,
        showChevron: false,
        leading: ExcludeSemantics(
          child: MiniAppIconTile(
            emoji: app.iconEmoji,
            iconUrl: app.iconUrl,
            accent: MiniAppIconTile.resolveAccent(
              app.accentColor,
              fallback: context.colors.accent,
            ),
            size: _CatalogAppPages.iconSize,
          ),
        ),
        onTap: () => onOpen(app),
        onLongPress: actions,
      ),
    );
  }
}

class _CatalogContextActions extends StatelessWidget {
  const _CatalogContextActions({
    required this.onActions,
    required this.child,
  });

  final VoidCallback onActions;
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.contextMenu): onActions,
      const SingleActivator(LogicalKeyboardKey.f10, shift: true): onActions,
    },
    child: GestureDetector(
      onSecondaryTap: onActions,
      excludeFromSemantics: true,
      child: child,
    ),
  );
}

class _CatalogPageDots extends StatelessWidget {
  const _CatalogPageDots({
    required this.pages,
    required this.current,
    required this.onSelected,
  });

  final int pages;
  final int current;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final count = pages.clamp(1, 5);
    final start = (current - count ~/ 2).clamp(0, pages - count);
    final colors = context.colors;
    final l10n = MaterialLocalizations.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var page = start; page < start + count; page++)
          Flexible(
            child: AppPressable(
              key: ValueKey('catalog-page-$page'),
              semanticsLabel: l10n.tabLabel(
                tabIndex: page + 1,
                tabCount: pages,
              ),
              semanticsSelected: page == current,
              onTap: () => onSelected(page),
              pressedScale: 1,
              child: SizedBox.square(
                dimension: kMinInteractiveDimension,
                child: Center(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: page == current ? colors.ink : colors.muted,
                    ),
                    child: const SizedBox.square(dimension: 7),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
