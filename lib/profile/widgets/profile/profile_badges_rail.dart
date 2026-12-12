part of 'profile_widgets.dart';

class ProfileBadgesRail extends StatelessWidget {
  const ProfileBadgesRail({
    required this.badges,
    required this.totalBadges,
    this.onAll,
    this.onBadge,
    super.key,
  });

  final List<GamificationBadge> badges;
  final int totalBadges;
  final VoidCallback? onAll;
  final ValueChanged<GamificationBadge>? onBadge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: AppSectionTitle(
            title: l10n.profileAchievements,
            action: totalBadges > 0 ? l10n.profileAllBadges(totalBadges) : null,
            onActionTap: onAll,
            topMargin: 28,
            bottomPadding: 14,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
          child: FeaturedBadgeSlot(onTap: onAll),
        ),
        if (badges.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
            child: AppEmptyState.compact(title: l10n.profileBadgesEmpty),
          )
        else
          SizedBox(
            height: badges
                .map((badge) => _heightOf(context, badge))
                .reduce((a, b) => a > b ? a : b),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screen,
              ),
              itemCount: badges.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final badge = badges[index];
                final onBadge = this.onBadge;
                return _BadgeCard(
                  badge: badge,
                  onTap: onBadge == null ? null : () => onBadge(badge),
                );
              },
            ),
          ),
      ],
    );
  }

  double _heightOf(BuildContext context, GamificationBadge badge) {
    double measure(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: 84);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final sub = badge.isEarned
        ? badge.description
        : context.l10n.profileBadgeSoon((badge.progress * 100).round());
    return (79 +
            measure(
              badge.name,
              AppText.sans(13, FontWeight.w700, height: 1.2),
            ) +
            measure(sub, AppText.sans(11, FontWeight.w500)))
        .ceilToDouble();
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard({required this.badge, this.onTap});

  final GamificationBadge badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final tier = BadgeTier.fromRarity(badge.rarity);
    final fg = badge.isEarned ? tier.ink(colors) : colors.muted;
    final bg = badge.isEarned ? colors.tintOf(fg, .10) : colors.surface;
    final sub = badge.isEarned
        ? badge.description
        : l10n.profileBadgeSoon((badge.progress * 100).round());
    final status = badge.isEarned
        ? l10n.profileBadgeEarned
        : l10n.profileBadgeLocked;
    return AppCard(
      width: 112,
      radius: AppRadius.row,
      color: bg,
      padding: const EdgeInsets.all(AppSpacing.sectionGap),
      onTap: onTap,
      semanticsLabel: '${badge.name}, $status, $sub',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
            ),
            child: BadgeGlyph(badgeId: badge.id, color: fg, size: 23),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            badge.name,
            style: AppText.sans(
              13,
              FontWeight.w700,
              height: 1.2,
            ).copyWith(color: colors.ink),
          ),
          const SizedBox(height: 3),
          Text(
            sub,
            style: AppText.sans(
              11,
              FontWeight.w500,
            ).copyWith(color: colors.muted),
          ),
        ],
      ),
    );
  }
}
