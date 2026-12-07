part of 'mini_apps_catalog.dart';

class _CatalogCategories extends StatelessWidget {
  const _CatalogCategories({required this.onChanged});

  final ValueChanged<MiniAppCategory?> onChanged;

  @override
  Widget build(BuildContext context) => AppCategorySection(
    title: context.l10n.miniAppsCategories,
    rows: [
      for (final category in MiniAppCategory.values)
        AppCategoryRow(
          key: ValueKey('browse-category-${category.name}'),
          title: miniAppCategoryLabel(context, category),
          icon: switch (category) {
            .study => AppLineIcon.book,
            .campus => AppLineIcon.map,
            .tools => AppLineIcon.settings,
            .fun => AppLineIcon.smile,
            .social => AppLineIcon.people,
            .other => AppLineIcon.grid,
          },
          onTap: () => onChanged(category),
        ),
    ],
  );
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.category, required this.onChanged});

  final MiniAppCategory? category;
  final ValueChanged<MiniAppCategory?> onChanged;

  @override
  Widget build(BuildContext context) => AppChipRow<MiniAppCategory?>(
    key: const ValueKey('mini-apps-categories'),
    value: category,
    onChanged: onChanged,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
    items: [
      for (final value in <MiniAppCategory?>[null, ...MiniAppCategory.values])
        AppChipRowItem(
          value: value,
          label: miniAppCategoryLabel(context, value),
        ),
    ],
  );
}
