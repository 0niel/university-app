part of 'mini_apps_catalog.dart';

class _CatalogSectionLabel extends StatelessWidget {
  const _CatalogSectionLabel({
    required this.title,
    this.bottomPadding = AppSpacing.md,
  });

  final String title;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
    child: AppSectionTitle(title: title, bottomPadding: bottomPadding),
  );
}
