import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

class MiniAppCardSkeleton extends StatelessWidget {
  const MiniAppCardSkeleton({this.featured = false, super.key});

  final bool featured;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    double lineHeight(TextStyle style) =>
        scaler.scale(style.fontSize!) * style.height!;
    return AppGlassSurface(
      tone: AppGlassTone.subtle,
      borderRadius: AppRadius.card,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          const NinjaSkeleton(
            width: 48,
            height: 48,
            radius: AppRadius.iconTileLarge,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NinjaSkeleton.bar(
                  height: lineHeight(AppText.heading),
                  widthFactor: .65,
                ),
                const SizedBox(height: 3),
                NinjaSkeleton.bar(height: lineHeight(AppText.bodyRegular)),
                const SizedBox(height: 6),
                NinjaSkeleton.bar(
                  height: lineHeight(AppText.captionSmall),
                  widthFactor: .45,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          const NinjaSkeleton(
            width: 18,
            height: 18,
            radius: AppRadius.focusOutline,
          ),
        ],
      ),
    );
  }
}
