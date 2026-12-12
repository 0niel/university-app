import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/services/models/service_entry.dart';
import 'package:rtu_mirea_app/services/view/widgets/service_row.dart';

class ServicesGrid extends StatelessWidget {
  const ServicesGrid({
    required this.entries,
    required this.editMode,
    required bool Function(ServiceEntry) isFavorite,
    required this.onOpen,
    required this.onToggleFavorite,
    this.compact = false,
    super.key,
  }) : _favoriteBuilder = isFavorite,
       _sliver = false;

  const ServicesGrid.sliver({
    required this.entries,
    required this.editMode,
    required bool Function(ServiceEntry) isFavorite,
    required this.onOpen,
    required this.onToggleFavorite,
    this.compact = false,
    super.key,
  }) : _favoriteBuilder = isFavorite,
       _sliver = true;

  final List<ServiceEntry> entries;
  final bool editMode;
  final bool Function(ServiceEntry) _favoriteBuilder;
  final ValueChanged<ServiceEntry> onOpen;
  final ValueChanged<ServiceEntry> onToggleFavorite;
  final bool compact;
  final bool _sliver;

  static int columnsFor(BuildContext context, double width) {
    if (MediaQuery.textScalerOf(context).scale(16) >= 24 || width < 245) {
      return 1;
    }
    if (width >= 900) return 4;
    if (width >= 620) return 3;
    return 2;
  }

  static Widget row(
    int offset,
    int columns,
    int count,
    IndexedWidgetBuilder itemBuilder,
    BuildContext context,
  ) => Padding(
    padding: EdgeInsets.only(top: offset == 0 ? 0 : AppSpacing.cardGap),
    child: Row(
      spacing: AppSpacing.cardGap,
      children: [
        for (var column = 0; column < columns; column++)
          Expanded(
            child: offset + column < count
                ? IndexedSemantics(
                    index: offset + column,
                    child: itemBuilder(context, offset + column),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    ),
  );

  Widget _buildItem(BuildContext context, int index) {
    final entry = entries[index];
    return ServiceRow(
      key: ValueKey(entry.id),
      entry: entry,
      editMode: editMode,
      favorite: _favoriteBuilder(entry),
      compact: compact,
      onTap: () => onOpen(entry),
      onToggleFavorite: () => onToggleFavorite(entry),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_sliver) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final columns = columnsFor(context, constraints.maxWidth);
          return Column(
            children: [
              for (var index = 0; index < entries.length; index += columns)
                row(index, columns, entries.length, _buildItem, context),
            ],
          );
        },
      );
    }
    final layouts = <int, Widget>{};
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final columns = columnsFor(context, constraints.crossAxisExtent);
        return layouts.putIfAbsent(
          columns,
          () => SliverList.builder(
            itemCount: (entries.length / columns).ceil(),
            addSemanticIndexes: false,
            itemBuilder: (context, index) => row(
              index * columns,
              columns,
              entries.length,
              _buildItem,
              context,
            ),
          ),
        );
      },
    );
  }
}
