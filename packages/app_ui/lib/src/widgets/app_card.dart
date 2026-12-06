import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/theme/app_surface_style.dart';
import 'package:app_ui/src/widgets/app_pressable.dart';
import 'package:flutter/widgets.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.margin,
    this.radius = AppRadius.card,
    this.color,
    this.tinted = false,
    this.onTap,
    this.onLongPress,
    this.width,
    this.height,
    this.alignment,
    this.semanticsLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? color;
  final bool tinted;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final background = color ?? (tinted ? colors.tint : colors.surface);

    final outline = AppSurfaceStyle.contentOutline(context);
    final corners = BorderRadius.circular(radius);
    Widget content = Container(
      width: width,
      height: height,
      alignment: alignment,
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: corners,
        border: outline,
      ),
      child: child,
    );

    if (onTap != null || onLongPress != null) {
      content = AppPressable(
        onTap: onTap,
        onLongPress: onLongPress,
        semanticsLabel: semanticsLabel,
        child: content,
      );
    }

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    return content;
  }
}
