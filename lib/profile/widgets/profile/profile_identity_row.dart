part of 'profile_widgets.dart';

class ProfileIdentityRow extends StatelessWidget {
  const ProfileIdentityRow({
    required this.name,
    required this.meta,
    this.userId,
    this.onTap,
    super.key,
  });

  final String name;
  final String meta;
  final String? userId;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppFeatureCard.identity(
      onTap: onTap,
      semanticsLabel: name,
      leading: FeaturedBadgeAvatar(
        userId: userId,
        badgeSize: 24,
        child: AppAvatar(name: name, size: 76, color: colors.accent),
      ),
      trailing: onTap == null
          ? null
          : SizedBox.square(
              dimension: AppIconSize.md + AppSpacing.md * 2,
              child: Center(
                child: AppLineIconWidget(
                  AppLineIcon.chevronR,
                  size: AppIconSize.md,
                  color: colors.muted,
                ),
              ),
            ),
      title: Text(name, maxLines: 3, overflow: TextOverflow.ellipsis),
      subtitle: meta.isEmpty
          ? null
          : Text(meta, maxLines: 3, overflow: TextOverflow.ellipsis),
    );
  }
}
