import 'package:app_ui/src/spacing/app_spacing.dart';
import 'package:app_ui/src/widgets/app_line_icon.dart';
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
  static const double titleBottomPadding = AppSpacing.sm;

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
            bottomPadding: titleBottomPadding,
          ),
        ),
        SliverList.list(children: rows),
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

  static const double iconSize = AppIconSize.md;

  final String title;
  final AppLineIcon icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppListRow(
    title: title,
    titleMaxLines: null,
    leading: AppLineIconWidget(icon, size: iconSize),
    isFirst: true,
    horizontalPadding: 0,
    strong: true,
    onTap: onTap,
  );
}
