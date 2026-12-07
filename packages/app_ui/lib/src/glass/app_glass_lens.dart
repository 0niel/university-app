import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/glass/app_glass_backend.dart';
import 'package:app_ui/src/glass/app_glass_lite.dart';
import 'package:app_ui/src/glass/app_glass_renderer.dart';
import 'package:app_ui/src/glass/app_glass_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

class AppGlassLens extends StatelessWidget {
  const AppGlassLens({
    required this.style,
    required this.child,
    required this.borderRadius,
    required this.fallbackColor,
    this.inlineControl = false,
    super.key,
  });

  static const _transparentLiteGlow = LiquidGlassLight.glow(
    thickness: 4,
    intensity: .05,
  );
  static const _noGlow = LiquidGlassLight.glow(thickness: 0);

  final LiquidGlassStyle style;
  final Widget child;
  final double borderRadius;
  final Color fallbackColor;
  final bool inlineControl;

  @override
  Widget build(BuildContext context) {
    final enabled = AppGlassTheme.of(context).enabled;
    if (AppGlassBackend.compositesGlass) {
      final corners = BorderRadius.circular(borderRadius);
      return ClipRRect(
        borderRadius: corners,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: enabled ? style.color : fallbackColor,
            borderRadius: corners,
            border: enabled && MediaQuery.highContrastOf(context)
                ? Border.all(
                    color: context.colors.ink.withValues(alpha: .7),
                    width: 1.25,
                  )
                : null,
          ),
          child: child,
        ),
      );
    }
    final Widget background;
    if (!enabled) {
      background = ColoredBox(color: fallbackColor);
    } else if (inlineControl && Scrollable.maybeOf(context) != null) {
      background = DecoratedBox(
        decoration: BoxDecoration(
          color: style.color,
          borderRadius: BorderRadius.circular(borderRadius),
          border: MediaQuery.highContrastOf(context)
              ? Border.all(
                  color: context.colors.ink.withValues(alpha: .7),
                  width: 1.25,
                )
              : null,
        ),
      );
    } else if (style.liteGlass) {
      final glass = AppGlassLite(
        shape:
            style.shape ??
            LiquidGlassShape.roundedRectangle(cornerRadius: borderRadius),
        specular: style.specular,
        glow: style.glow == _transparentLiteGlow ? _noGlow : style.glow,
        blur: style.blur,
        magnification: style.magnification,
        color: style.color,
        child: const SizedBox.expand(),
      );
      background = style.magnification == 1
          ? RepaintBoundary(child: glass)
          : glass;
    } else {
      background = AppGlassRenderer(style: style, borderRadius: borderRadius);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: background,
              ),
            ),
          ),
          LiquidGlassBatch.exclude(
            child: AppGlassRendererScope(backdropKey: null, child: child),
          ),
        ],
      ),
    );
  }
}
