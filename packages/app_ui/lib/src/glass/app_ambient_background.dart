import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/glass/app_glass_theme.dart';
import 'package:flutter/material.dart';

class AppAmbientBackground extends StatelessWidget {
  const AppAmbientBackground({
    required this.child,
    this.accentColor,
    super.key,
  });

  final Widget child;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final accent = accentColor;
    return ColoredBox(
      color: accent != null && AppGlassTheme.of(context).enabled
          ? Color.alphaBlend(accent.withValues(alpha: .025), colors.canvas)
          : colors.canvas,
      child: child,
    );
  }
}
