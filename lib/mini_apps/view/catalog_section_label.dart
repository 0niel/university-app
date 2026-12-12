part of 'mini_apps_catalog.dart';

class _CatalogSectionLabel extends StatelessWidget {
  const _CatalogSectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
    child: AppSectionTitle(title: title),
  );
}
