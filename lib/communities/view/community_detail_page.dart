import 'dart:async';

import 'package:app_ui/app_ui.dart';
import 'package:community_catalog_repository/community_catalog_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rtu_mirea_app/communities/communities.dart';
import 'package:rtu_mirea_app/feed/widgets/page_action_bar.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class CommunityDetailPage extends StatelessWidget {
  const CommunityDetailPage({
    required this.entry,
    required this.categoryTitle,
    super.key,
  });

  final CommunityCatalogEntry entry;
  final String categoryTitle;

  Future<void> _open(BuildContext context) async {
    var opened = false;
    try {
      final uri = entry.safeUri;
      if (uri != null) {
        opened = await launchUrl(uri, mode: .externalApplication);
      }
    } on Exception catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      showNinjaToast(context, message: context.l10n.error, showCheck: false);
    }
  }

  Future<void> _share(BuildContext context) async {
    try {
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          text: entry.url,
          title: entry.title,
          sharePositionOrigin: box == null
              ? null
              : Rect.fromPoints(
                  box.localToGlobal(Offset.zero),
                  box.localToGlobal(box.size.bottomRight(Offset.zero)),
                ),
        ),
      );
    } on Exception catch (_) {
      if (context.mounted) {
        showNinjaToast(
          context,
          message: context.l10n.shareFailed,
          showCheck: false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final saved = context.watch<JoinedCommunitiesCubit>();
    final selected = saved.isJoined(entry.id);
    final tone = communityCategoryTone(colors, categoryTitle);
    return Scaffold(
      backgroundColor: colors.canvas,
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.zero,
          AppSpacing.screen,
          ninjaBottomInset(context) + AppSpacing.lg,
        ),
        children: [
          PageActionBar(
            onBack: () => Navigator.of(context).maybePop(),
            actions: [
              AppHeaderCircleButton(
                action: AppHeaderAction(
                  icon: AppLineIcon.share,
                  semanticsLabel: l10n.share,
                  onTap: () => unawaited(_share(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.screen),
          LayoutBuilder(
            builder: (context, constraints) {
              final stacked =
                  constraints.maxWidth < 300 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.4;
              final avatar = CommunityTile(
                name: entry.title,
                logoUrl: entry.logoUrl,
                size: 72,
                radius: AppRadius.card,
                background: colors.tintOf(tone),
                foreground: tone,
              );
              final identity = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: AppText.sectionLarge.copyWith(color: colors.ink),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    communityMeta(l10n, entry, categoryTitle: categoryTitle),
                    style: AppText.subtext.copyWith(color: colors.muted),
                  ),
                ],
              );
              return stacked
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.md,
                      children: [avatar, identity],
                    )
                  : Row(
                      spacing: AppSpacing.lg,
                      children: [
                        avatar,
                        Expanded(child: identity),
                      ],
                    );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          CommunityJoinButton(
            label: selected ? l10n.communitiesSaved : l10n.communitiesSave,
            joined: selected,
            onTap: () => saved.toggle(entry.id),
          ),
          if (entry.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sectionGap),
            Text(
              entry.description,
              style: AppText.bodyRegular.copyWith(
                color: colors.ink,
                height: 1.45,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.fieldGap),
          _CommunityStats(
            entries: [
              ('${entry.membersCount ?? '—'}', l10n.communityStatMembers),
              (communityPlatformLabel(l10n, entry), l10n.communityStatPlatform),
              (
                categoryTitle.isEmpty ? '—' : categoryTitle,
                l10n.communityStatCategory,
              ),
            ],
          ),
          AppSectionTitle(
            title: l10n.communityFeed,
            action: l10n.communityWrite,
            onActionTap: () => unawaited(_open(context)),
          ),
          NinjaEmptyState(
            title: l10n.communityFeedEmpty,
            message: l10n.communityFeedEmptySub,
            actionLabel: l10n.communityOpenChat,
            onAction: () => unawaited(_open(context)),
          ),
        ],
      ),
    );
  }
}

class _CommunityStats extends StatelessWidget {
  const _CommunityStats({required this.entries});

  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            constraints.maxWidth < 300 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.4;
        final stats = [
          for (final (value, label) in entries)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppText.headlineStrong.copyWith(color: colors.ink),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  label,
                  style: AppText.caption.copyWith(color: colors.muted),
                ),
              ],
            ),
        ];
        return DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: stacked
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.md,
                    children: stats,
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [for (final stat in stats) Expanded(child: stat)],
                  ),
          ),
        );
      },
    );
  }
}
