import 'dart:math' as math;

import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:rtu_mirea_app/gamification/view/badge_glyph.dart';

class BadgeStage extends StatelessWidget {
  const BadgeStage({
    required this.badgeId,
    required this.tier,
    required this.size,
    this.locked = false,
    this.reveal = false,
    super.key,
  });

  final String? badgeId;
  final BadgeTier tier;
  final double size;
  final bool locked;
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = locked ? colors.muted : tier.ink(colors);
    final child = Center(
      child: badgeId == null
          ? AppLineIconWidget(AppLineIcon.plus, size: size * .4, color: ink)
          : BadgeGlyph(badgeId: badgeId!, color: ink, size: size * .58),
    );
    final effect = locked ? BadgeTier.common : tier;
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);

    return SizedBox.square(
      dimension: size,
      child: reveal && !reduceMotion && effect.index >= BadgeTier.epic.index
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: NinjaMotion.of(context) * 2,
              curve: Curves.easeOutCubic,
              child: child,
              builder: (context, amount, child) => CustomPaint(
                painter: _TierEffect(effect, ink, amount),
                child: child,
              ),
            )
          : CustomPaint(painter: _TierEffect(effect, ink, 1), child: child),
    );
  }
}

class _TierEffect extends CustomPainter {
  const _TierEffect(this.tier, this.ink, this.amount);

  final BadgeTier tier;
  final Color ink;
  final double amount;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * .44;
    final bounds = Rect.fromCircle(center: center, radius: radius);
    final wash = switch (tier) {
      .common => .06,
      .rare => .12,
      .epic => .19,
      .legendary => .25,
    };
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            ink.withValues(alpha: wash),
            ink.withValues(alpha: 0),
          ],
        ).createShader(bounds),
    );
    if (tier == BadgeTier.common) return;
    final stroke = Paint()
      ..color = ink.withValues(alpha: tier == BadgeTier.rare ? .25 : .42)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1, size.shortestSide / 90);
    canvas.drawArc(
      bounds,
      math.pi * .17,
      math.pi * .55 * amount,
      false,
      stroke,
    );
    if (tier == BadgeTier.rare) return;
    canvas.drawArc(
      bounds,
      math.pi * 1.08,
      math.pi * .52 * amount,
      false,
      stroke,
    );
    final dot = Paint()..color = ink.withValues(alpha: .64 * amount);
    canvas.drawCircle(
      center + Offset(radius * .82, -radius * .58),
      radius * .06,
      dot,
    );
    if (tier != BadgeTier.legendary) return;
    canvas.drawArc(
      bounds.deflate(radius * .16),
      -.37,
      1.3 * amount,
      false,
      stroke,
    );
    final glint = center + Offset(-radius * .91, radius * .39);
    final tip = radius * .13 * amount;
    canvas
      ..drawLine(glint.translate(-tip, 0), glint.translate(tip, 0), stroke)
      ..drawLine(glint.translate(0, -tip), glint.translate(0, tip), stroke);
  }

  @override
  bool shouldRepaint(_TierEffect oldDelegate) =>
      oldDelegate.tier != tier ||
      oldDelegate.ink != ink ||
      oldDelegate.amount != amount;
}
