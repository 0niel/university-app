import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rtu_mirea_app/gamification/cubit/featured_badges_cubit.dart';
import 'package:rtu_mirea_app/gamification/view/badge_glyph.dart';
import 'package:rtu_mirea_app/gamification/view/featured_badge.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';

class FeaturedBadgeSlot extends StatelessWidget {
  const FeaturedBadgeSlot({this.onTap, this.onOpenBadge, super.key});

  final VoidCallback? onTap;
  final ValueChanged<String>? onOpenBadge;

  @override
  Widget build(BuildContext context) {
    final viewerId = context.select<FeaturedBadgesCubit?, String?>(
      (cubit) => cubit?.state.viewerId,
    );
    if (viewerId == null) return const SizedBox.shrink();
    final badge = watchFeaturedBadge(context, viewerId);
    final colors = context.colors;
    final l10n = context.l10n;
    final tier = BadgeTier.fromRarity(badge?.rarity ?? 'common');
    final ink = tier.ink(colors);
    final onOpenBadge = this.onOpenBadge;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppListGroup(
        children: [
          AppListRow(
            isFirst: true,
            strong: true,
            title: badge?.name ?? l10n.badgeFeaturedEmpty,
            titleMaxLines: 2,
            subtitle: badge == null
                ? l10n.badgeFeaturedChooseHint
                : l10n.badgeFeaturedLabel,
            leading: AppIconTile(
              background: badge == null
                  ? colors.surface2
                  : colors.tintOf(ink, .12),
              foreground: ink,
              icon: badge == null ? AppLineIcon.plus : null,
              child: badge == null
                  ? null
                  : BadgeGlyph(badgeId: badge.id, color: ink, size: 23),
            ),
            onTap: badge != null && onOpenBadge != null
                ? () => onOpenBadge(badge.id)
                : onTap,
          ),
        ],
      ),
    );
  }
}
