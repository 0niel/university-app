part of 'friend_marker.dart';

class _AvatarBubble extends StatelessWidget {
  const _AvatarBubble({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    return FeaturedBadgeAvatar(
      userId: friend.userId,
      child: Container(
        padding: const .all(kFriendMarkerRingWidth),
        decoration: BoxDecoration(
          color: context.colors.surface,
          shape: .circle,
        ),
        child: AppAvatar(name: friend.fullName, size: kFriendMarkerAvatarSize),
      ),
    );
  }
}
