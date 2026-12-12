part of 'badges_tab.dart';

class _RecentlyUnlockedCard extends StatelessWidget {
  const _RecentlyUnlockedCard({required this.badge});

  final GamificationBadge badge;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return AppCard(
      onTap: () => unawaited(showBadgeDetails(context, badge)),
      child: Row(
        children: [
          BadgeStage(
            badgeId: badge.id,
            tier: BadgeTier.fromRarity(badge.rarity),
            size: 46,
          ),
          const SizedBox(width: AppSpacing.sectionGap),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Text(
                  l10n.profileBadgeUnlocked,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppText.captionSmall.copyWith(color: colors.accent),
                ),
                const SizedBox(height: 3),
                Text(
                  badge.name,
                  maxLines: 2,
                  overflow: .ellipsis,
                  style: AppText.headline.copyWith(color: colors.ink),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  '+${badge.shurikenReward} ${l10n.ninjaRankShurikens}',
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: AppText.caption
                      .copyWith(color: colors.muted)
                      .copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
