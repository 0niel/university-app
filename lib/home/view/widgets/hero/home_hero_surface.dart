import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';

class HomeHeroSurface extends StatelessWidget {
  const HomeHeroSurface({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => AppGlassSurface(
    borderRadius: AppRadius.card,
    child: AppPressable(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}
