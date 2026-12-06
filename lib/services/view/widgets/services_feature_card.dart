import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/services/models/service_entry.dart';
import 'package:rtu_mirea_app/services/view/widgets/service_row.dart';

class ServicesFeatureCard extends StatelessWidget {
  const ServicesFeatureCard({
    required this.entry,
    required this.onTap,
    required this.onToggleFavorite,
    required this.editMode,
    required this.favorite,
    super.key,
  });

  final ServiceEntry entry;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final bool editMode;
  final bool favorite;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ServiceShortcut(
      key: ValueKey('service-feature-${entry.id}'),
      actionKey: editMode ? ValueKey('service-star-${entry.id}') : null,
      title: entry.title,
      description: entry.subtitle,
      icon: entry.model.icon,
      color: colors.lab,
      favorite: editMode ? favorite : null,
      onTap: editMode ? onToggleFavorite : onTap,
    );
  }
}
