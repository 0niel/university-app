import 'dart:math' as math;

import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/glass/app_glass_batch.dart';
import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/typography/typography.dart';
import 'package:app_ui/src/widgets/app_header_title.dart';
import 'package:app_ui/src/widgets/app_pressable.dart';
import 'package:app_ui/src/widgets/app_screen_header.dart';
import 'package:flutter/widgets.dart';

export 'app_control_surface_tone.dart';

class AppInnerHeader extends StatelessWidget {
  const AppInnerHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.onBack,
    this.backSemanticsLabel,
    this.actions = const <AppHeaderAction>[],
    this.trailingLabel,
    this.onTrailingLabelTap,
    this.padding,
    this.applyTopInset = true,
    this.titleStyle,
    this.controlTone = AppControlSurfaceTone.quiet,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final String? backSemanticsLabel;
  final List<AppHeaderAction> actions;
  final String? trailingLabel;
  final VoidCallback? onTrailingLabelTap;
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
    final subtitle = this.subtitle;
    final trailingLabel = this.trailingLabel;

    return Padding(
      padding:
          padding ??
          EdgeInsets.fromLTRB(
            AppSpacing.screen,
            top,
            AppSpacing.screen,
            AppSpacing.zero,
          ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final painter = trailingLabel == null
              ? null
              : (TextPainter(
                  text: TextSpan(
                    text: trailingLabel,
                    style: AppText.subtext,
                  ),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                  locale: Localizations.maybeLocaleOf(context),
                )..layout());
          final double available = math.max(
            0,
            constraints.maxWidth -
                (onBack == null
                    ? 0
                    : AppControlSize.buttonMedium + AppSpacing.md) -
                actions.length * (AppControlSize.buttonMedium + AppSpacing.sm) -
                AppSpacing.md,
          );
          final double trailingWidth = math.min(
            available * .55,
            math.max(
              onTrailingLabelTap == null ? 0.0 : AppControlSize.buttonMedium,
              (painter?.width ?? 0) +
                  (onTrailingLabelTap == null ? 0 : AppSpacing.sm),
            ),
          );
          painter?.dispose();
          final header = Row(
            children: [
              if (onBack != null) ...[
                AppHeaderCircleButton.back(
                  onTap: onBack,
                  semanticsLabel: backSemanticsLabel,
                  controlTone: controlTone,
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Expanded(
                child: AppGlassBatch.exclude(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppHeaderTitle(title, style: titleStyle),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle,
                          style: AppText.subtext.copyWith(color: colors.muted),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (trailingLabel != null) ...[
                const SizedBox(width: AppSpacing.md),
                SizedBox(
                  width: trailingWidth,
                  child: AppGlassBatch.exclude(
                    child: AppPressable(
                      onTap: onTrailingLabelTap,
                      semanticsLabel: trailingLabel,
                      semanticsButton: onTrailingLabelTap != null,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppControlSize.buttonMedium,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: onTrailingLabelTap == null
                                ? AppSpacing.zero
                                : AppSpacing.xs,
                          ),
                          child: Center(
                            child: Text(
                              trailingLabel,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.subtext.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              for (final action in actions) ...[
                const SizedBox(width: AppSpacing.sm),
                AppHeaderCircleButton(
                  action: action,
                  controlTone: controlTone,
                ),
              ],
            ],
          );
          return controlTone == AppControlSurfaceTone.glass
              ? AppGlassBatch.controls(child: header)
              : header;
        },
      ),
    );
  }
}
