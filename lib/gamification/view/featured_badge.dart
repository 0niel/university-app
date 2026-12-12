import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:rtu_mirea_app/gamification/cubit/featured_badges_cubit.dart';
import 'package:rtu_mirea_app/gamification/view/badge_glyph.dart';

GamificationBadgeSummary? watchFeaturedBadge(
  BuildContext context,
  String? userId,
) {
  final selection = context
      .select<
        FeaturedBadgesCubit?,
        ({
          String? viewerId,
          GamificationBadgeSummary? badge,
        })
      >(
        (cubit) => (
          viewerId: cubit?.state.viewerId,
          badge: cubit?.state.badges[userId],
        ),
      );
  if (selection.viewerId != null) {
    context.read<FeaturedBadgesCubit?>()?.request(userId);
  }
  return selection.badge;
}

class FeaturedBadgeMark extends StatelessWidget {
  const FeaturedBadgeMark({required this.userId, this.size = 20, super.key})
    : _onAvatar = false,
      _fallback = null;

  const FeaturedBadgeMark.onAvatar({
    required this.userId,
    this.size = 18,
    this._fallback,
    super.key,
  }) : _onAvatar = true;

  final String? userId;
  final double size;
  final bool _onAvatar;
  final Widget? _fallback;

  @override
  Widget build(BuildContext context) {
    final badge = watchFeaturedBadge(context, userId);
    return badge == null
        ? _fallback ?? const SizedBox.shrink()
        : _BadgeMark(badge: badge, size: size, onAvatar: _onAvatar);
  }
}

class FeaturedBadgeAvatar extends StatelessWidget {
  const FeaturedBadgeAvatar({
    required this.userId,
    required this.child,
    this.badgeSize = 18,
    this.alignment = AlignmentDirectional.topEnd,
    super.key,
  });

  final String? userId;
  final Widget child;
  final double badgeSize;
  final AlignmentDirectional alignment;

  @override
  Widget build(BuildContext context) {
    final badge = watchFeaturedBadge(context, userId);
    if (badge == null) return child;
    return Stack(
      alignment: alignment,
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Align(
              alignment: alignment,
              child: _BadgeMark(badge: badge, size: badgeSize, onAvatar: true),
            ),
          ),
        ),
      ],
    );
  }
}

class _BadgeMark extends StatelessWidget {
  const _BadgeMark({
    required this.badge,
    required this.size,
    this.onAvatar = false,
  });

  final GamificationBadgeSummary badge;
  final double size;
  final bool onAvatar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tier = BadgeTier.fromRarity(badge.rarity);
    final tint = tier.ink(colors);
    return Semantics(
      label: '${badge.name}, ${tier.label(context)}',
      child: DecoratedBox(
        decoration: onAvatar
            ? BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.line),
                shape: BoxShape.circle,
              )
            : const BoxDecoration(),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: BadgeGlyph(
              badgeId: badge.id,
              color: tint,
              size: onAvatar ? size * .63 : size * .85,
            ),
          ),
        ),
      ),
    );
  }
}
