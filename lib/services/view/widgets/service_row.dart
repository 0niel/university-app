import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/services/models/service_entry.dart';

class ServiceRow extends StatelessWidget {
  const ServiceRow({
    required this.entry,
    required this.onTap,
    super.key,
    this.editMode = false,
    this.favorite = false,
    this.onToggleFavorite,
    this.compact = false,
    this.showDescription = false,
  });

  final ServiceEntry entry;
  final VoidCallback onTap;
  final bool editMode;
  final bool favorite;
  final VoidCallback? onToggleFavorite;
  final bool compact;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final tone = entry.tone ?? entry.model.color;
    return ServiceShortcut(
      key: ValueKey('service-row-${entry.id}'),
      actionKey: editMode ? ValueKey('service-star-${entry.id}') : null,
      title: entry.title,
      description: entry.subtitle,
      icon: entry.model.icon,
      color: tone,
      favorite: editMode ? favorite : null,
      compact: compact,
      showDescription:
          showDescription &&
          (entry.model.routePath != '/services/apps' ||
              entry.subtitle != context.l10n.serviceAppsSub) &&
          entry.subtitle != context.l10n.serviceExternalSub,
      onTap: editMode ? onToggleFavorite ?? onTap : onTap,
    );
  }
}

class ServiceShortcut extends StatelessWidget {
  const ServiceShortcut({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.onTap,
    super.key,
    this.actionKey,
    this.favorite,
    this.compact = false,
    this.showDescription = false,
  });

  final String title;
  final String description;
  final AppLineIcon icon;
  final Color color;
  final VoidCallback? onTap;
  final Key? actionKey;
  final bool? favorite;
  final bool compact;
  final bool showDescription;

  @override
  Widget build(BuildContext context) {
    final summary = description.trim();
    final hasSummary =
        summary.isNotEmpty &&
        summary.toLowerCase() != title.trim().toLowerCase();
    return AppServiceShortcut(
      key: actionKey,
      title: title,
      icon: icon,
      color: color,
      description: showDescription && hasSummary ? summary : null,
      compact: compact,
      favorite: favorite,
      semanticsLabel: [
        title,
        if (hasSummary) summary,
        if (favorite == true) context.l10n.servicesFavoriteRemove,
        if (favorite == false) context.l10n.servicesFavoriteAdd,
      ].join(', '),
      onTap: onTap,
    );
  }
}
