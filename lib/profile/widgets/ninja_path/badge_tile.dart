import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:rtu_mirea_app/gamification/cubit/featured_badges_cubit.dart';
import 'package:rtu_mirea_app/gamification/view/badge_glyph.dart';
import 'package:rtu_mirea_app/gamification/view/badge_stage.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/profile/widgets/profile_progress_bar.dart';

class BadgeTile extends StatelessWidget {
  const BadgeTile({required this.badge, this.onTap, super.key});

  final GamificationBadge badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final earned = badge.isEarned;
    final tier = BadgeTier.fromRarity(badge.rarity);
    final tint = tier.ink(colors);
    final selected = context.select<FeaturedBadgesCubit?, bool>(
      (cubit) => cubit?.state.ownBadge?.id == badge.id,
    );
    final progress = badge.progress.clamp(0.0, 1.0);
    final percent = (progress * 100).round().clamp(0, 99);

    return Semantics(
      selected: selected,
      value: earned
          ? l10n.profileBadgeEarned
          : '${l10n.profileBadgeLocked}, $percent%',
      child: AppCard(
        onTap: onTap,
        semanticsLabel: '${badge.name}, ${tier.label(context)}',
        radius: AppRadius.tile,
        padding: const EdgeInsets.all(AppSpacing.sm),
        color: selected ? colors.tintOf(tint, .13) : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox.expand(),
                  BadgeStage(
                    badgeId: badge.id,
                    tier: tier,
                    size: 58,
                    locked: !earned,
                  ),
                  if (selected || !earned)
                    PositionedDirectional(
                      end: 2,
                      top: 2,
                      child: AppLineIconWidget(
                        selected ? AppLineIcon.check : AppLineIcon.lock,
                        color: selected ? tint : colors.muted,
                        size: 14,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              badge.name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.labelStrong.copyWith(
                color: earned ? colors.ink : colors.muted,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              selected ? l10n.badgeFeaturedLabel : tier.label(context),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.captionSmall.copyWith(
                color: earned ? tint : colors.muted,
              ),
            ),
            if (!earned) ...[
              const SizedBox(height: AppSpacing.xs),
              ProfileProgressBar(value: progress, label: '$percent%'),
            ],
          ],
        ),
      ),
    );
  }
}
