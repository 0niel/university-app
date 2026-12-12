import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/widgets/app_icon_tile.dart';
import 'package:app_ui/src/widgets/app_line_icon.dart';
import 'package:app_ui/src/widgets/app_list_group.dart';
import 'package:app_ui/src/widgets/app_list_row.dart';
import 'package:app_ui/src/widgets/app_section_title.dart';
import 'package:flutter/widgets.dart';

class AppCategorySection extends StatelessWidget {
  const AppCategorySection({
    required this.title,
    required this.rows,
    super.key,
  });

  static const double titleTopMargin = AppSpacing.xlg;
  static const double titleBottomPadding = AppSpacing.md;

  final String title;
  final List<AppCategoryRow> rows;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
    sliver: SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: AppSectionTitle(
            title: title,
            topMargin: titleTopMargin,
          ),
        ),
        AppSliverListGroup(
          dividerIndent:
              AppSpacing.lg + AppCategoryRow.iconSize + AppSpacing.md,
          itemCount: rows.length,
          itemBuilder: (_, index) => rows[index],
        ),
      ],
    ),
  );
}

class AppCategoryRow extends StatelessWidget {
  const AppCategoryRow({
    required this.title,
    required this.icon,
    required this.onTap,
    super.key,
  });

  static const double iconSize = AppControlSize.iconTile;

  final String title;
  final AppLineIcon icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppListRow(
    title: title,
    titleMaxLines: null,
    leading: AppIconTile(icon: icon, iconSize: AppIconSize.md),
    dense: true,
    strong: true,
    onTap: onTap,
  );
}
