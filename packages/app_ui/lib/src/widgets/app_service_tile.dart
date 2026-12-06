import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/glass/app_glass_surface.dart';
import 'package:app_ui/src/ninja/surfaces/ninja_skeleton.dart';
import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/typography/typography.dart';
import 'package:app_ui/src/widgets/app_line_icon.dart';
import 'package:app_ui/src/widgets/app_pressable.dart';
import 'package:flutter/widgets.dart';

enum _ServiceTileStyle { regular, compact, skeleton }

class AppServiceTile extends StatelessWidget {
  const AppServiceTile({
    required this.emoji,
    required this.color,
    super.key,
    this.label,
    this.semanticsLabel,
    this.solid = false,
    this.onTap,
    this.size = 56,
  }) : icon = null,
       _style = _ServiceTileStyle.regular;

  const AppServiceTile.icon({
    required this.icon,
    required this.color,
    super.key,
    this.label,
    this.semanticsLabel,
    this.solid = false,
    this.onTap,
    this.size = 56,
  }) : emoji = null,
       _style = _ServiceTileStyle.regular;

  const AppServiceTile.compact({
    required this.icon,
    required this.color,
    required this.label,
    super.key,
    this.semanticsLabel,
    this.onTap,
  }) : emoji = null,
       solid = false,
       size = 48,
       _style = _ServiceTileStyle.compact;

  const AppServiceTile.skeleton({super.key})
    : emoji = null,
      icon = null,
      color = const Color(0x00000000),
      label = null,
      semanticsLabel = null,
      solid = false,
      onTap = null,
      size = 48,
      _style = _ServiceTileStyle.skeleton;

  final String? emoji;
  final Widget? icon;
  final Color color;
  final String? label;
  final String? semanticsLabel;
  final bool solid;
  final VoidCallback? onTap;
  final double size;
  final _ServiceTileStyle _style;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final compact = _style != _ServiceTileStyle.regular;
    final loading = _style == _ServiceTileStyle.skeleton;
    final labelText = label;
    final tile = loading
        ? NinjaSkeleton(height: size, width: size, radius: AppRadius.lg)
        : _ServiceIcon(
            size: size,
            color: color,
            icon: icon,
            emoji: emoji,
            solid: solid,
            compact: compact,
          );
    final content = Padding(
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 2, vertical: 8)
          : EdgeInsets.zero,
      child: labelText == null && !loading
          ? tile
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                tile,
                SizedBox(height: compact ? 7 : AppSpacing.sm),
                if (loading)
                  NinjaSkeleton(
                    height:
                        MediaQuery.textScalerOf(context).scale(
                          AppText.quickActionLabel.fontSize!,
                        ) *
                        AppText.quickActionLabel.height!,
                    widthFactor: .6,
                  )
                else
                  Text(
                    labelText!,
                    maxLines: compact
                        ? MediaQuery.textScalerOf(context).scale(1) > 1.5
                              ? 3
                              : 1
                        : 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style:
                        (compact
                                ? AppText.quickActionLabel
                                : AppText.subtextStrong)
                            .copyWith(color: colors.ink),
                  ),
              ],
            ),
    );
    if (loading) return ExcludeSemantics(child: content);
    return AppPressable(
      onTap: onTap,
      enabled: onTap != null,
      semanticsLabel: semanticsLabel ?? labelText ?? emoji ?? '',
      semanticsButton: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minWidth: AppControlSize.touchTarget,
          minHeight: AppControlSize.touchTarget,
        ),
        child: Align(widthFactor: 1, heightFactor: 1, child: content),
      ),
    );
  }
}

class AppServiceShortcut extends StatelessWidget {
  const AppServiceShortcut({
    required this.title,
    required this.icon,
    required this.color,
    required this.semanticsLabel,
    required this.onTap,
    super.key,
    this.description,
    this.compact = false,
    this.favorite,
  });

  final String title;
  final AppLineIcon icon;
  final Color color;
  final String semanticsLabel;
  final VoidCallback? onTap;
  final String? description;
  final bool compact;
  final bool? favorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final largeText = MediaQuery.textScalerOf(context).scale(16) >= 24;
    final lines = largeText ? null : 2;
    final overflow = largeText ? TextOverflow.visible : TextOverflow.ellipsis;
    final detail = description;
    final serviceIcon = _ServiceIcon(
      size: detail == null || compact ? 36 : 40,
      color: color,
      icon: AppLineIconWidget(icon),
      compact: true,
    );
    return AppPressable(
      semanticsLabel: semanticsLabel,
      semanticsToggled: favorite,
      semanticsButton: true,
      enabled: onTap != null,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: detail != null && !compact
              ? 60
              : compact
              ? AppControlSize.touchTarget
              : 48,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: detail != null && !compact
                ? AppSpacing.sm
                : AppSpacing.xs,
          ),
          child: Row(
            spacing: AppSpacing.sm,
            children: [
              if (favorite case final selected?)
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    serviceIcon,
                    PositionedDirectional(
                      bottom: -3,
                      end: -3,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.canvas,
                          shape: BoxShape.circle,
                        ),
                        child: AppLineIconWidget(
                          selected ? AppLineIcon.check : AppLineIcon.plus,
                          size: 15,
                          color: selected ? colors.accent : colors.muted,
                        ),
                      ),
                    ),
                  ],
                )
              else
                serviceIcon,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xxs,
                  children: [
                    Text(
                      title,
                      style: AppText.heading.copyWith(color: colors.ink),
                      maxLines: lines,
                      overflow: overflow,
                    ),
                    if (detail != null)
                      Text(
                        detail,
                        style: (compact ? AppText.subtext : AppText.bodyRegular)
                            .copyWith(
                              color: colors.muted,
                            ),
                        maxLines: lines,
                        overflow: overflow,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceIcon extends StatelessWidget {
  const _ServiceIcon({
    required this.size,
    required this.color,
    required this.compact,
    this.icon,
    this.emoji,
    this.solid = false,
  });

  final double size;
  final Color color;
  final bool compact;
  final Widget? icon;
  final String? emoji;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = compact ? size * AppRadius.lg / 48 : size * .3;
    final glyphSize = compact ? size / 2 : AppIconSize.lg;
    final glyph = Center(
      child: icon == null
          ? Text(
              emoji ?? '',
              style: AppText.sans(size * .46, FontWeight.w500, height: 1),
            )
          : IconTheme(
              data: IconThemeData(
                color: solid ? colors.onAccent : color,
                size: glyphSize,
              ),
              child: SizedBox.square(
                dimension: glyphSize,
                child: FittedBox(child: icon),
              ),
            ),
    );
    return SizedBox.square(
      dimension: size,
      child: solid
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(radius),
              ),
              child: glyph,
            )
          : AppGlassSurface(
              borderRadius: radius,
              tint: color,
              color: compact ? colors.tintOf(color) : null,
              tone: AppGlassTone.subtle,
              child: glyph,
            ),
    );
  }
}
