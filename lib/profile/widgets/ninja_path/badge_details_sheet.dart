import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:rtu_mirea_app/gamification/cubit/featured_badges_cubit.dart';
import 'package:rtu_mirea_app/gamification/view/badge_glyph.dart';
import 'package:rtu_mirea_app/gamification/view/badge_stage.dart';
import 'package:rtu_mirea_app/gamification/view/featured_badge.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/profile/widgets/profile_progress_bar.dart';

Future<void> showBadgeDetails(BuildContext context, GamificationBadge badge) {
  final cubit = context.read<FeaturedBadgesCubit?>();
  final content = _BadgeDetails(badge: badge);
  return showAppSheet<void>(
    context,
    child: cubit == null
        ? content
        : BlocProvider.value(value: cubit, child: content),
  );
}

class _BadgeDetails extends StatefulWidget {
  const _BadgeDetails({required this.badge});

  final GamificationBadge badge;

  @override
  State<_BadgeDetails> createState() => _BadgeDetailsState();
}

class _BadgeDetailsState extends State<_BadgeDetails> {
  bool _failed = false;

  Future<void> _select(String? badgeId) async {
    setState(() => _failed = false);
    final success = await context.read<FeaturedBadgesCubit>().select(badgeId);
    if (!mounted) return;
    if (success) {
      Navigator.of(context).pop();
    } else {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final badge = widget.badge;
    final colors = context.colors;
    final l10n = context.l10n;
    final tier = BadgeTier.fromRarity(badge.rarity);
    final owner = context
        .select<FeaturedBadgesCubit?, ({String? id, bool saving})>(
          (cubit) =>
              (id: cubit?.state.viewerId, saving: cubit?.state.saving ?? false),
        );
    final selected = watchFeaturedBadge(context, owner.id)?.id == badge.id;
    final canEquip = owner.id != null && badge.isEarned;
    final progress = badge.progress.clamp(0.0, 1.0);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: BadgeStage(
            badgeId: badge.id,
            tier: tier,
            size: 112,
            reveal: true,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${tier.label(context)} · ${badge.category}',
          textAlign: TextAlign.center,
          style: AppText.label.copyWith(color: tier.ink(colors)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          badge.name,
          textAlign: TextAlign.center,
          style: AppText.section.copyWith(color: colors.ink),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          badge.description,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: colors.muted),
        ),
        const SizedBox(height: AppSpacing.md),
        Center(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (badge.xpReward > 0) AppChip(label: '+${badge.xpReward} XP'),
              if (badge.shurikenReward > 0)
                AppChip(
                  label: '+${badge.shurikenReward} ${l10n.ninjaRankShurikens}',
                ),
              AppChip(
                label: selected
                    ? l10n.badgeFeaturedLabel
                    : badge.isEarned
                    ? l10n.profileBadgeEarned
                    : l10n.profileBadgeLocked,
                leadingIcon: badge.isEarned
                    ? AppLineIcon.check
                    : AppLineIcon.lock,
              ),
            ],
          ),
        ),
        if (!badge.isEarned) ...[
          const SizedBox(height: AppSpacing.md),
          ProfileProgressBar(
            value: progress,
            label: '${(progress * 100).round().clamp(0, 99)}%',
          ),
        ],
        if (canEquip) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.badgeFeaturedHint,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: colors.muted),
          ),
          const SizedBox(height: AppSpacing.md),
          if (_failed) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.badgeSaveFailed,
                textAlign: TextAlign.center,
                style: AppText.caption.copyWith(color: colors.exam),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          AppPillButton(
            expanded: true,
            label: owner.saving
                ? l10n.badgeSaving
                : selected
                ? l10n.badgeUnequip
                : l10n.badgeEquip,
            background: selected ? colors.surface2 : colors.accent,
            foreground: selected ? colors.ink : colors.onAccent,
            onPressed: owner.saving
                ? null
                : () => unawaited(_select(selected ? null : badge.id)),
          ),
        ],
      ],
    );
  }
}
