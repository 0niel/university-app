import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:mini_apps_repository/mini_apps_repository.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';

class MiniAppCardMeta extends StatelessWidget {
  const MiniAppCardMeta({
    required this.app,
    this.stacked = false,
    super.key,
  });

  final MiniApp app;
  final bool stacked;

  static String rating(MiniApp app) =>
      app.ratingCount > 0 ? app.ratingAvg.toStringAsFixed(1) : '—';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final score = rating(app);
    final metrics = [
      Row(
        mainAxisSize: .min,
        spacing: AppSpacing.xxs,
        children: [
          AppLineIconWidget(
            .star,
            size: AppIconSize.xxs,
            color: app.ratingCount > 0 ? colors.accent : colors.muted,
          ),
          Text(
            score,
            semanticsLabel: '${l10n.miniAppsStatsRating}: $score',
            style: AppText.tabular(
              AppText.captionSmall.copyWith(color: colors.ink),
            ),
          ),
        ],
      ),
      Text(
        l10n.miniAppsLaunches(app.launchCount),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: stacked ? TextAlign.center : TextAlign.start,
        style: AppText.captionSmall.copyWith(color: colors.muted),
      ),
    ];
    if (stacked) {
      return Column(spacing: AppSpacing.xxs, children: metrics);
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xxs,
      children: metrics,
    );
  }
}
