part of '../people_widgets.dart';

class NinjaFriendsTab extends StatelessWidget {
  const NinjaFriendsTab({
    required this.friends,
    required this.requests,
    required this.pendingResponseIds,
    required this.onRespond,
    required this.onAdd,
    super.key,
    this.now,
  });

  final List<Friend> friends;
  final List<FriendRequest> requests;
  final Set<String> pendingResponseIds;
  final Future<void> Function({
    required String friendshipId,
    required bool accept,
  })
  onRespond;
  final Future<void> Function() onAdd;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final currentTime = now ?? DateTime.now();
    final textScaler = MediaQuery.textScalerOf(context);
    final live = friends
        .where((friend) {
          final updatedAt = friend.locationUpdatedAt;
          return friend.hasLocation &&
              updatedAt != null &&
              currentTime.difference(updatedAt.toLocal()).inMinutes < 30;
        })
        .toList(growable: false);

    const inset = EdgeInsets.symmetric(horizontal: AppSpacing.screen);
    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              10,
              AppSpacing.screen,
              0,
            ),
            child: PeopleMapBanner(live: live),
          ),
        ),
        if (requests.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: NinjaPeopleSectionHeader(
              l10n.peopleRequestsLabel(requests.length),
            ),
          ),
          SliverPadding(
            padding: inset,
            sliver: SliverList.separated(
              itemCount: requests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, index) {
                final request = requests[index];
                return FriendRequestRow(
                  request: request,
                  pending: pendingResponseIds.contains(request.friendshipId),
                  onRespond: onRespond,
                );
              },
            ),
          ),
        ],
        if (live.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: NinjaPeopleSectionHeader(l10n.peopleLiveNow),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height:
                  64 + textScaler.scale(12) * 1.3 + textScaler.scale(11) * 1.3,
              child: ListView.separated(
                scrollDirection: .horizontal,
                padding: inset,
                itemCount: live.length,
                separatorBuilder: (_, _) => const SizedBox(width: 16),
                itemBuilder: (context, index) => SizedBox(
                  width: 72 + textScaler.scale(12),
                  child: _liveFriend(colors, live[index]),
                ),
              ),
            ),
          ),
        ],
        if (friends.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const .fromLTRB(
                AppSpacing.screen,
                28,
                AppSpacing.screen,
                0,
              ),
              child: NinjaEmptyState(
                title: l10n.peopleEmptyFriendsTitle,
                message: l10n.peopleEmptyFriendsSub,
                icon: AppLineIconWidget(
                  AppLineIcon.people,
                  color: colors.muted,
                ),
                actionLabel: l10n.peopleFindFriends,
                onAction: () => unawaited(onAdd()),
              ).animateEmptyState(),
            ),
          )
        else ...[
          SliverToBoxAdapter(
            child: NinjaPeopleSectionHeader(l10n.peopleAllFriends),
          ),
          SliverPadding(
            padding: inset,
            sliver: SliverList.builder(
              itemCount: friends.length,
              itemBuilder: (_, index) => Padding(
                padding: const .symmetric(vertical: AppSpacing.sm),
                child: PeopleFriendRow(
                  friend: friends[index],
                  now: currentTime,
                ),
              ),
            ),
          ),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ],
    );
  }

  Widget _liveFriend(AppColors colors, Friend friend) {
    final firstName = friend.fullName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .firstOrNull;
    return Column(
      children: [
        Stack(
          children: [
            FeaturedBadgeAvatar(
              userId: friend.userId,
              badgeSize: 22,
              child: NinjaAvatar(
                initials: ninjaInitials(friend.fullName),
                size: 56,
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const .all(2),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  shape: .circle,
                ),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colors.accent,
                    shape: .circle,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          firstName ?? friend.fullName,
          maxLines: 1,
          overflow: .ellipsis,
          style: AppText.caption.copyWith(
            fontWeight: .w600,
            height: 1.3,
            color: colors.ink,
          ),
        ),
        if (friend.mood.isNotEmpty)
          Text(
            friend.mood,
            maxLines: 1,
            overflow: .ellipsis,
            style: const TextStyle(fontSize: 11, height: 1.3),
          ),
      ],
    );
  }
}
