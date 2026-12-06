part of 'primary_schedule_card.dart';

class _MineTag extends StatelessWidget {
  const _MineTag();

  @override
  Widget build(BuildContext context) {
    return Text(
      context.l10n.scheduleHubMineBadge,
      style: AppText.captionStrong.copyWith(color: context.colors.muted),
    );
  }
}
