import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';
import 'package:rtu_mirea_app/free_rooms/widgets/free_room_view_model.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';

class FreeRoomRow extends StatelessWidget {
  const FreeRoomRow({required this.room, this.onTap, super.key});

  final FreeRoomViewModel room;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final tone = room.urgent ? colors.exam : colors.lecture;
    final untilLabel = room.untilLabel(l10n);

    final subtitle = room.subtitle(l10n);
    return AppPressable(
      onTap: onTap,
      pressedScale: 1,
      semanticsLabel: '${room.name}, $subtitle, $untilLabel',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: ExcludeSemantics(
          child: Row(
            children: [
              AppIconTile(
                size: 44,
                radius: AppRadius.tile,
                background: colors.tintOf(tone),
                child: Text(
                  room.tileLabel,
                  style: AppText.subtextBold.copyWith(color: tone),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      room.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.heading.copyWith(color: colors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: colors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      untilLabel,
                      style: AppText.tabular(
                        AppText.subtextBold,
                      ).copyWith(color: tone),
                    ),
                    if (room.leftLabel(l10n) case final left?) ...[
                      const SizedBox(height: 2),
                      Text(
                        left,
                        style: AppText.caption.copyWith(color: colors.muted),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
