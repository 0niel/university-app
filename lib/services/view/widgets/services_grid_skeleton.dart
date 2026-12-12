import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/services/view/widgets/services_grid.dart';

class ServicesGridSkeleton extends StatelessWidget {
  const ServicesGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) => NinjaSkeletonGroup(
    semanticsLabel: context.l10n.loadingContent,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final columns = ServicesGrid.columnsFor(context, constraints.maxWidth);
        return Column(
          children: [
            for (var index = 0; index < 2; index++)
              ServicesGrid.row(
                index * columns,
                columns,
                columns * 2,
                (_, _) => const AppCard(
                  height: 60,
                  radius: AppRadius.field,
                  padding: EdgeInsets.all(AppSpacing.gap),
                  child: Row(
                    children: [
                      NinjaSkeleton(width: 36, height: 36),
                      SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: NinjaSkeleton.bar(height: 14),
                      ),
                    ],
                  ),
                ),
                context,
              ),
          ],
        );
      },
    ),
  );
}
