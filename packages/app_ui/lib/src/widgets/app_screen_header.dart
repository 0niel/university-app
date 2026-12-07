import 'dart:math' as math;

import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/glass/app_glass_batch.dart';
import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/typography/typography.dart';
import 'package:app_ui/src/widgets/app_control_surface.dart';
import 'package:app_ui/src/widgets/app_header_action.dart';
import 'package:app_ui/src/widgets/app_header_text_action.dart';
import 'package:app_ui/src/widgets/app_header_title.dart';
import 'package:app_ui/src/widgets/app_line_icon.dart';
import 'package:app_ui/src/widgets/app_pressable.dart';
import 'package:flutter/material.dart';

export 'app_control_surface_tone.dart';
export 'app_header_action.dart';
export 'app_header_text_action.dart';

class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    required this.title,
    super.key,
    this.overline,
    this.subtitle,
    this.actions = const <AppHeaderAction>[],
    this.leading,
    this.trailing,
    this.textAction,
    this.padding,
    this.applyTopInset = true,
    this.titleStyle,
    this.controlTone = AppControlSurfaceTone.quiet,
  }) : assert(
         trailing == null || textAction == null,
         'Use either trailing or textAction.',
       );

  final String title;
  final String? overline;
  final String? subtitle;
  final List<AppHeaderAction> actions;
  final Widget? leading;
  final Widget? trailing;
  final AppHeaderTextAction? textAction;
  final EdgeInsetsGeometry? padding;
  final bool applyTopInset;
  final TextStyle? titleStyle;
  final AppControlSurfaceTone controlTone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final top = applyTopInset
        ? math.max(
            AppSpacing.screenTop,
            MediaQuery.paddingOf(context).top + AppSpacing.md,
          )
        : 0.0;

    final overline = this.overline;
    final subtitle = this.subtitle;
    final insets =
        (padding ??
                EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  top,
                  AppSpacing.screen,
                  AppSpacing.zero,
                ))
            .resolve(Directionality.of(context));

    final textAction = this.textAction;
    Widget buildHeader({double labelWidth = 0, double labelHeight = 0}) {
      final actionOverlays = Stack(
        children: [
          for (final (index, action) in actions.indexed)
            Positioned.fill(
              child: _HeaderActionOverlay(
                action: action,
                index: actions.length - index - 1,
                padding: insets,
                controlTone: controlTone,
              ),
            ),
        ],
      );
      return Stack(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: actions.isEmpty && textAction == null
                  ? 0
                  : AppControlSize.buttonMedium,
            ),
            child: Padding(
              padding: insets,
              child: Row(
                crossAxisAlignment: textAction == null
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.end,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (overline != null) ...[
                          Text(
                            overline.toUpperCase(),
                            style: AppText.overline.copyWith(
                              color: colors.muted,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xsm),
                        ],
                        AppHeaderTitle(
                          title,
                          style: titleStyle ?? AppText.screenHeader,
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: AppSpacing.xsm),
                          Text(
                            subtitle,
                            style: AppText.subtext.copyWith(
                              color: colors.muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.md),
                    trailing!,
                  ],
                  if (textAction != null) ...[
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(width: labelWidth, height: labelHeight),
                  ],
                  for (var index = 0; index < actions.length; index++) ...[
                    const SizedBox(width: AppSpacing.sm),
                    const SizedBox.square(
                      dimension: AppControlSize.iconButtonCompact,
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (textAction != null)
            PositionedDirectional(
              bottom: insets.bottom,
              end:
                  (Directionality.of(context) == TextDirection.ltr
                      ? insets.right
                      : insets.left) +
                  actions.length *
                      (AppControlSize.iconButtonCompact + AppSpacing.sm),
              width: labelWidth,
              height: math.max(labelHeight, AppControlSize.buttonMedium),
              child: AppPressable(
                key: textAction.key,
                onTap: textAction.onTap,
                enabled: textAction.onTap != null,
                semanticsButton: true,
                semanticsLabel: textAction.label,
                pressedScale: 1,
                child: Align(
                  alignment: AlignmentDirectional.bottomEnd,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Text(
                      textAction.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppText.labelStrong.copyWith(color: colors.accent),
                    ),
                  ),
                ),
              ),
            ),
          if (actions.isNotEmpty)
            Positioned.fill(
              child: controlTone == AppControlSurfaceTone.glass
                  ? AppGlassBatch.controls(child: actionOverlays)
                  : actionOverlays,
            ),
        ],
      );
    }

    if (textAction == null) return buildHeader();
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = math.max(
          0,
          constraints.maxWidth -
              insets.horizontal -
              actions.length *
                  (AppControlSize.iconButtonCompact + AppSpacing.sm),
        );
        final textPainter = TextPainter(
          text: TextSpan(text: textAction.label, style: AppText.labelStrong),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 2,
          ellipsis: '…',
        )..layout(maxWidth: availableWidth * .45);
        final labelWidth = math.max(
          AppControlSize.buttonMedium,
          textPainter.width,
        );
        final labelHeight = textPainter.height + AppSpacing.sm * 2;
        textPainter.dispose();
        return buildHeader(labelWidth: labelWidth, labelHeight: labelHeight);
      },
    );
  }
}

class AppHeaderCircleButton extends StatelessWidget {
  const AppHeaderCircleButton({
    required this.action,
    super.key,
    this.size = AppControlSize.iconButtonCompact,
    this.background,
    this.foreground,
    this.iconSize = AppIconSize.lg,
    this.visualAlignment = Alignment.center,
    this.controlTone = AppControlSurfaceTone.quiet,
  });

  AppHeaderCircleButton.back({
    required VoidCallback? onTap,
    String? semanticsLabel,
    super.key,
    this.size = AppControlSize.iconButtonCompact,
    this.background,
    this.foreground,
    this.iconSize = AppIconSize.lg,
    this.visualAlignment = Alignment.center,
    this.controlTone = AppControlSurfaceTone.quiet,
  }) : action = AppHeaderAction(
         icon: AppLineIcon.chevronL,
         onTap: onTap,
         semanticsLabel: semanticsLabel,
       );

  final AppHeaderAction action;
  final double size;
  final Color? background;
  final Color? foreground;
  final double iconSize;
  final AlignmentGeometry visualAlignment;
  final AppControlSurfaceTone controlTone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = foreground ?? (action.onTap == null ? colors.muted : colors.ink);
    final isBack = action.icon == AppLineIcon.chevronL;
    final icon = isBack && Directionality.of(context) == TextDirection.rtl
        ? AppLineIcon.chevronR
        : action.icon ?? AppLineIcon.more;
    final label =
        action.semanticsLabel ??
        (isBack
            ? Localizations.of<MaterialLocalizations>(
                context,
                MaterialLocalizations,
              )?.backButtonTooltip
            : null);
    final visual = SizedBox.square(
      dimension: math.max(size, AppControlSize.buttonMedium),
      child: Align(
        alignment: visualAlignment,
        child: AppControlSurface(
          color: action.hasOwnSurface
              ? const Color(0x00000000)
              : background ??
                    (controlTone == AppControlSurfaceTone.quiet
                        ? Colors.transparent
                        : colors.surface),
          borderRadius: AppRadius.full,
          tone: action.hasOwnSurface
              ? AppControlSurfaceTone.quiet
              : controlTone,
          enabled: action.onTap != null,
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              clipBehavior: Clip.none,
              fit: StackFit.expand,
              children: [
                Center(
                  child: action.child == null
                      ? AppLineIconWidget(
                          icon,
                          size: iconSize,
                          color: fg,
                        )
                      : AppGlassBatch.exclude(child: action.child!),
                ),
                if (action.badge)
                  PositionedDirectional(
                    top: size * .18,
                    end: size * .18,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: action.badgeColor ?? colors.accent,
                        shape: BoxShape.circle,
                      ),
                      child: const SizedBox.square(dimension: 7),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return AppPressable(
      onTap: action.onTap,
      enabled: action.onTap != null,
      semanticsLabel: label,
      semanticsButton: true,
      semanticsSelected: action.selected,
      child: label == null
          ? visual
          : Tooltip(message: label, excludeFromSemantics: true, child: visual),
    );
  }
}

class _HeaderActionOverlay extends StatelessWidget {
  const _HeaderActionOverlay({
    required this.action,
    required this.index,
    required this.padding,
    required this.controlTone,
  });

  final AppHeaderAction action;
  final int index;
  final EdgeInsets padding;
  final AppControlSurfaceTone controlTone;

  @override
  Widget build(BuildContext context) {
    const visualSize = AppControlSize.iconButtonCompact;
    const targetSize = AppControlSize.buttonMedium;
    const spare = targetSize - visualSize;
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowHeight = constraints.maxHeight - padding.vertical;
        final visualTop = padding.top + (rowHeight - visualSize) / 2;
        final targetTop = (visualTop - spare / 2)
            .clamp(0.0, math.max(0, constraints.maxHeight - targetSize))
            .toDouble();
        final visualEnd =
            (direction == TextDirection.ltr ? padding.right : padding.left) +
            index * (visualSize + AppSpacing.sm);
        final double targetEnd = math.max(0, visualEnd - spare / 2);
        return Stack(
          children: [
            PositionedDirectional(
              top: targetTop,
              end: targetEnd,
              width: targetSize,
              height: targetSize,
              child: AppHeaderCircleButton(
                action: action,
                controlTone: controlTone,
                visualAlignment: AlignmentDirectional(
                  1 - 2 * (visualEnd - targetEnd) / spare,
                  2 * (visualTop - targetTop) / spare - 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class AppHeaderPillButton extends StatelessWidget {
  const AppHeaderPillButton({
    required this.label,
    super.key,
    this.onTap,
    this.trailingIcon = AppLineIcon.chevronD,
    this.background,
  });

  final String label;
  final VoidCallback? onTap;
  final AppLineIcon? trailingIcon;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = trailingIcon;

    return AppPressable(
      onTap: onTap,
      semanticsLabel: label,
      semanticsButton: true,
      child: Container(
        height: AppControlSize.iconButtonCompact,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sectionGap),
        decoration: BoxDecoration(
          color: background ?? colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.labelStrong.copyWith(color: colors.ink),
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: AppSpacing.xsm),
              AppLineIconWidget(
                icon,
                size: AppIconSize.xs,
                color: colors.muted,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
