import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';

enum BadgeTier {
  common,
  rare,
  epic,
  legendary;

  static BadgeTier fromRarity(String rarity) => switch (rarity) {
    'rare' => rare,
    'epic' => epic,
    'legendary' => legendary,
    _ => common,
  };

  Color ink(AppColors colors) => switch (this) {
    common => colors.muted,
    rare => colors.accent,
    epic => colors.lab,
    legendary => colors.warn,
  };

  String label(BuildContext context) => switch (this) {
    common => context.l10n.badgeTierCommon,
    rare => context.l10n.badgeTierRare,
    epic => context.l10n.badgeTierEpic,
    legendary => context.l10n.badgeTierLegendary,
  };
}

class BadgeGlyph extends StatelessWidget {
  const BadgeGlyph({
    required this.badgeId,
    required this.color,
    required this.size,
    super.key,
  });

  final String badgeId;
  final Color color;
  final double size;

  static const _icons = {
    'streak_3': 'ember',
    'streak_7': 'bolt',
    'streak_30': 'summit',
    'streak_100': 'comet',
    'quests_10': 'orbit',
    'quests_50': 'compass',
    'material_1': 'notebook',
    'material_5': 'books',
    'material_25': 'archive',
    'material_50': 'wing-book',
    'review_1': 'quill',
    'reviews_3': 'prism-star',
    'reviews_10': 'comments',
    'reviews_25': 'waveform',
    'reviews_50': 'nib',
    'deadline_10': 'checked',
    'deadline_25': 'hourglass',
    'friend_1': 'links',
    'friends_5': 'people',
    'friends_15': 'campus-star',
    'polls_5': 'ballot',
    'poll_create': 'note',
    'polls_20': 'pulse',
    'rsvp_3': 'ticket',
    'rsvp_15': 'orbital-ticket',
    'lostfound_1': 'find',
    'lostfound_5': 'archive-search',
    'market_1': 'bag',
    'mentor': 'podium',
    'mentor_5': 'lantern',
  };

  @override
  Widget build(BuildContext context) {
    final icon = _icons[badgeId];
    if (icon == null) return _fallback;
    return Image.asset(
      'assets/badge_glyphs/$icon.png',
      width: size,
      height: size,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => _fallback,
    );
  }

  Widget get _fallback => AppLineIconWidget(
    AppLineIcon.spark,
    size: size,
    color: color,
  );
}
