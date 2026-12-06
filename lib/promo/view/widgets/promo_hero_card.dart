import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

class PromoHeroCard extends StatelessWidget {
  const PromoHeroCard({
    required this.accent,
    required this.emoji,
    required this.title,
    super.key,
    this.badge,
    this.subtitle,
    this.tags = const [],
  });

  final Color accent;
  final String emoji;
  final String title;
  final String? badge;
  final String? subtitle;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final badge = this.badge;
    final subtitle = this.subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colors.tintOf(accent),
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                ),
                child: Text(emoji, style: AppText.sectionLarge),
              ),
              if (badge != null) ...[
                const SizedBox(width: AppSpacing.md),
                Flexible(
                  child: Text(
                    badge,
                    style: AppText.subtextBold.copyWith(color: colors.muted),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(title, style: AppText.displaySmall.copyWith(color: colors.ink)),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.gap),
            Text(
              subtitle,
              style: AppText.bodyLarge.copyWith(color: colors.muted),
            ),
          ],
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              tags.join('  ·  '),
              style: AppText.caption.copyWith(color: colors.muted),
            ),
          ],
        ],
      ),
    );
  }
}
