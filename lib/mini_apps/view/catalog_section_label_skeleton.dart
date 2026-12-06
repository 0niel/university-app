part of 'mini_apps_catalog.dart';

class _CatalogSectionLabelSkeleton extends StatelessWidget {
  const _CatalogSectionLabelSkeleton({
    required this.width,
    this.topMargin = AppSpacing.section,
    this.bottomPadding = AppSpacing.md,
  });

  final double width;
  final double topMargin;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.screen,
      topMargin,
      AppSpacing.screen,
      bottomPadding,
    ),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: NinjaSkeleton(
        width: width,
        height:
            MediaQuery.textScalerOf(context).scale(AppText.section.fontSize!) *
            AppText.section.height!,
        radius: AppRadius.skeleton,
      ),
    ),
  );
}
