part of 'badges_tab.dart';

enum _BadgeFilter { all, earned, locked }

class BadgeCollection extends StatefulWidget {
  const BadgeCollection({
    required this.badges,
    this.recentlyUnlocked,
    super.key,
  });

  final List<GamificationBadge> badges;
  final GamificationBadge? recentlyUnlocked;

  @override
  State<BadgeCollection> createState() => _BadgeCollectionState();
}

class _BadgeCollectionState extends State<BadgeCollection> {
  _BadgeFilter _filter = _BadgeFilter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final badges = widget.badges;
    final grouped = <String, List<GamificationBadge>>{};
    for (final badge in badges) {
      if (_filter == _BadgeFilter.earned && !badge.isEarned ||
          _filter == _BadgeFilter.locked && badge.isEarned) {
        continue;
      }
      (grouped[badge.category] ??= []).add(badge);
    }
    final categories = grouped.keys.toList()..sort();
    final recentlyUnlocked = widget.recentlyUnlocked;
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: FeaturedBadgeSlot(
            onTap: () => setState(() => _filter = _BadgeFilter.earned),
            onOpenBadge: (id) {
              final badge = badges.where((badge) => badge.id == id).firstOrNull;
              if (badge != null) unawaited(showBadgeDetails(context, badge));
            },
          ),
        ),
        if (recentlyUnlocked != null)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: _RecentlyUnlockedCard(badge: recentlyUnlocked),
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final filter in _BadgeFilter.values)
                  AppFilterChip(
                    label: switch (filter) {
                      .all => l10n.badgeFilterAll,
                      .earned => l10n.badgeFilterEarned,
                      .locked => l10n.badgeFilterLocked,
                    },
                    isSelected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
              ],
            ),
          ),
        ),
        if (grouped.isEmpty)
          SliverToBoxAdapter(
            child: AppEmptyState.compact(title: l10n.badgeFilterEmpty),
          ),
        for (final category in categories)
          ..._category(category, grouped[category]!, badges),
      ],
    );
  }

  List<Widget> _category(
    String category,
    List<GamificationBadge> categoryEntries,
    List<GamificationBadge> allEntries,
  ) {
    final categoryBadges = _sorted(categoryEntries);
    final all = allEntries.where((badge) => badge.category == category);
    final earned = all.where((badge) => badge.isEarned).length;
    final layouts = <({int columns, double extent}), SliverGrid>{};
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _CategoryHeader(
            title: category,
            done: earned,
            total: all.length,
          ),
        ),
      ),
      SliverLayoutBuilder(
        builder: (context, constraints) {
          final spec = badgeGridSpec(context, constraints.crossAxisExtent);
          return layouts.putIfAbsent(
            spec,
            () => SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: spec.columns,
                mainAxisSpacing: AppSpacing.sm,
                crossAxisSpacing: AppSpacing.sm,
                mainAxisExtent: spec.extent,
              ),
              itemCount: categoryBadges.length,
              itemBuilder: (context, index) => BadgeTile(
                key: ValueKey(categoryBadges[index].id),
                badge: categoryBadges[index],
                onTap: () =>
                    unawaited(showBadgeDetails(context, categoryBadges[index])),
              ),
            ),
          );
        },
      ),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
    ];
  }

  List<GamificationBadge> _sorted(Iterable<GamificationBadge> source) =>
      source.toList()..sort((a, b) {
        if (a.isEarned != b.isEarned) return a.isEarned ? -1 : 1;
        if (!a.isEarned) {
          final progress = b.progress.compareTo(a.progress);
          if (progress != 0) return progress;
        }
        final tier = BadgeTier.fromRarity(b.rarity).index.compareTo(
          BadgeTier.fromRarity(a.rarity).index,
        );
        return tier == 0 ? a.name.compareTo(b.name) : tier;
      });
}
