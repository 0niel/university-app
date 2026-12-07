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
                0,
                columns,
                columns,
                (_, _) => const SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      NinjaSkeleton(width: 30, height: 30),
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
