part of 'mini_apps_catalog.dart';

class _CatalogSkeleton extends StatelessWidget {
  const _CatalogSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final labelSize = scaler.scale(16);
    final recentLabelHeight = scaler.scale(AppText.compact.fontSize!);
    final metricSize = scaler.scale(AppText.captionSmall.fontSize!);
    final compact = _CatalogLayout.compactHeight(context);
    return NinjaSkeletonGroup(
      semanticsLabel: context.l10n.loadingContent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = _CatalogAppPages.columns(
                constraints.maxWidth,
                labelSize,
              );
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screen,
                ),
                child: Column(
                  children: [
                    for (
                      var row = 0;
                      row < _CatalogAppPages.rowsPerPage(context);
                      row++
                    )
                      SizedBox(
                        height: _CatalogAppPages.rowHeight(
                          scaler.scale(AppText.bodyStrong.fontSize!),
                          descriptionSize: scaler.scale(
                            AppText.caption.fontSize!,
                          ),
                          metricSize: metricSize,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.lg,
                          children: [
                            for (var column = 0; column < columns; column++)
                              Expanded(
                                child: _CatalogRowSkeleton(
                                  hasDescription: true,
                                  key: ValueKey(
                                    'catalog-placeholder-$row-$column',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          if (!compact) ...[
            const _CatalogSectionLabelSkeleton(width: 92),
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: _RecentMiniApps.insets,
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: _RecentMiniApps.gap,
                  children: [
                    for (var index = 0; index < 3; index++)
                      SizedBox(
                        width: _RecentMiniApps.tileWidth(
                          context,
                          constraints.maxWidth -
                              _RecentMiniApps.insets.horizontal,
                        ),
                        child: Column(
                          children: [
                            const NinjaSkeleton(
                              width: _RecentMiniApps.iconSize,
                              height: _RecentMiniApps.iconSize,
                              radius: AppRadius.iconTileLarge,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SizedBox(
                              height: _RecentMiniApps.labelHeight(context),
                              child: Column(
                                spacing: AppSpacing.xs,
                                children: [
                                  NinjaSkeleton(
                                    width: 72,
                                    height: recentLabelHeight,
                                    radius: AppRadius.skeletonThin,
                                  ),
                                  NinjaSkeleton(
                                    width: 48,
                                    height: recentLabelHeight,
                                    radius: AppRadius.skeletonThin,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            NinjaSkeleton(
                              width: 28,
                              height: metricSize,
                              radius: AppRadius.skeletonThin,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            NinjaSkeleton(
                              width: 68,
                              height: metricSize,
                              radius: AppRadius.skeletonThin,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const _CatalogSectionLabelSkeleton(
              width: 108,
              topMargin: AppCategorySection.titleTopMargin,
              bottomPadding: AppCategorySection.titleBottomPadding,
            ),
            for (var index = 0; index < 3; index++)
              SizedBox(
                height: (labelSize * 1.25).clamp(
                  kMinInteractiveDimension,
                  double.infinity,
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                  child: _CatalogRowSkeleton(),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _CatalogRowSkeleton extends StatelessWidget {
  const _CatalogRowSkeleton({this.hasDescription = false, super.key});

  final bool hasDescription;

  @override
  Widget build(BuildContext context) {
    final icon = hasDescription
        ? _CatalogAppPages.iconSize
        : AppCategoryRow.iconSize;
    final scaler = MediaQuery.textScalerOf(context);
    final content = Row(
      spacing: AppSpacing.md,
      children: [
        NinjaSkeleton(width: icon, height: icon, radius: AppRadius.skeleton),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xxs,
            children: [
              NinjaSkeleton(
                width: 84,
                height: scaler.scale(12),
                radius: AppRadius.skeletonThin,
              ),
              if (hasDescription) ...[
                NinjaSkeleton(
                  width: 108,
                  height: scaler.scale(9),
                  radius: AppRadius.skeletonThin,
                ),
                NinjaSkeleton(
                  width: 78,
                  height: scaler.scale(8),
                  radius: AppRadius.skeletonThin,
                ),
              ],
            ],
          ),
        ),
      ],
    );
    if (!hasDescription) return content;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.actionInset),
      child: content,
    );
  }
}
