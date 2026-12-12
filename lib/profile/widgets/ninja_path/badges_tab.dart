import 'dart:async';
import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:rtu_mirea_app/gamification/view/badge_glyph.dart';
import 'package:rtu_mirea_app/gamification/view/badge_stage.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/profile/cubit/ninja_path_cubit.dart';
import 'package:rtu_mirea_app/profile/profile_layout.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/badge_details_sheet.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/badge_tile.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/featured_badge_slot.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/ninja_path_skeleton.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/ninja_path_tab_empty.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/ninja_path_tab_error.dart';

part 'badges_content.dart';
part 'category_header.dart';
part 'recently_unlocked_card.dart';

({int columns, double extent}) badgeGridSpec(
  BuildContext context,
  double width,
) {
  final scaler = MediaQuery.textScalerOf(context);
  final largeText = scaler.scale(1) >= ProfileLayout.largeTextScale;
  final columns = largeText
      ? ProfileLayout.largeTextBadgeColumns
      : ProfileLayout.badgeColumns;
  final minColumnWidth = largeText
      ? ProfileLayout.largeTextBadgeMinColumnWidth
      : ProfileLayout.badgeMinColumnWidth;
  double lineHeight(TextStyle style) =>
      scaler.scale(style.fontSize ?? 14) * (style.height ?? 1.3);
  return (
    columns: math.max(columns, (width / minColumnWidth).floor()),
    extent:
        (82 +
                2 * lineHeight(AppText.labelStrong) +
                (largeText ? 2 : 1.6) * lineHeight(AppText.captionSmall))
            .ceilToDouble(),
  );
}

class BadgesTab extends StatelessWidget {
  const BadgesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NinjaPathCubit, NinjaPathState>(
      buildWhen: (previous, current) =>
          previous.badgesStatus != current.badgesStatus ||
          !listEquals(previous.badges, current.badges) ||
          previous.recentlyUnlocked != current.recentlyUnlocked,
      builder: (context, state) => switch (state.badgesStatus) {
        .initial || .loading => const SliverToBoxAdapter(
          child: NinjaPathSkeleton.badges(key: ValueKey('badges-loading')),
        ),
        .error => SliverToBoxAdapter(
          child: NinjaPathTabError(
            key: const ValueKey('badges-error'),
            onRetry: () =>
                unawaited(context.read<NinjaPathCubit>().loadBadges()),
          ),
        ),
        .loaded when state.badges.isEmpty => const SliverToBoxAdapter(
          child: NinjaPathTabEmpty(
            key: ValueKey('badges-empty'),
            icon: AppLineIcon.trophy,
          ),
        ),
        .loaded => BadgeCollection(
          key: const ValueKey('badges-content'),
          badges: state.badges,
          recentlyUnlocked: state.recentlyUnlocked,
        ),
      },
    );
  }
}
