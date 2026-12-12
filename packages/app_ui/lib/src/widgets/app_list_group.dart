import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/theme/app_surface_style.dart';
import 'package:app_ui/src/widgets/app_divider.dart';
import 'package:flutter/widgets.dart';

class AppSliverListGroup extends StatelessWidget {
  const AppSliverListGroup({
    required this.itemCount,
    required this.itemBuilder,
    required this.dividerIndent,
    super.key,
  });

  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double dividerIndent;

  @override
  Widget build(BuildContext context) => DecoratedSliver(
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      border: AppSurfaceStyle.contentOutline(context),
    ),
    sliver: SliverList.separated(
      itemCount: itemCount,
      itemBuilder: itemBuilder,
      separatorBuilder: (_, _) => AppDivider(
        indent: dividerIndent,
        endIndent: AppSpacing.lg,
      ),
    ),
  );
}

class AppListGroup extends StatelessWidget {
  const AppListGroup({
    required this.children,
    super.key,
    this.radius = AppRadius.card,
    this.color,
    this.margin,
    this.dividerIndent = 0,
    this.showDividers = true,
  });

  final List<Widget> children;
  final double radius;
  final Color? color;
  final EdgeInsetsGeometry? margin;
  final double dividerIndent;
  final bool showDividers;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visible = children
        .where((child) => child is! SizedBox || child.child != null)
        .toList();
    final rows = <Widget>[];

    for (var i = 0; i < visible.length; i++) {
      rows.add(visible[i]);
      if (showDividers && i != visible.length - 1) {
        rows.add(
          AppDivider(
            indent: dividerIndent,
            color: colors.line.withValues(
              alpha: colors.line.a * (colors.isDark ? .62 : .75),
            ),
          ),
        );
      }
    }

    final corners = BorderRadius.circular(radius);
    final outline = AppSurfaceStyle.contentOutline(context);
    Widget group = Container(
      padding: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: color ?? colors.surface,
        borderRadius: corners,
        border: outline,
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        ),
      ),
    );

    if (margin != null) {
      group = Padding(padding: margin!, child: group);
    }
    return group;
  }
}
