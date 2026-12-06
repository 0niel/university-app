import 'package:app_ui/app_ui.dart';
import 'package:flutter/widgets.dart';

class StoryProgressBars extends StatelessWidget {
  const StoryProgressBars({
    required this.count,
    required this.index,
    required this.progress,
    super.key,
  });

  final int count;
  final int index;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox(
      width: double.infinity,
      height: 3,
      child: CustomPaint(
        painter: _ProgressPainter(
          count: count,
          index: index,
          progress: progress,
          color: context.colors.white,
          direction: Directionality.of(context),
        ),
      ),
    ),
  );
}

class _ProgressPainter extends CustomPainter {
  _ProgressPainter({
    required this.count,
    required this.index,
    required this.progress,
    required this.color,
    required this.direction,
  }) : super(repaint: progress);

  final int count;
  final int index;
  final Animation<double> progress;
  final Color color;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    if (count <= 0 || size.isEmpty) return;
    final pitch = size.width / count;
    final gap = AppSpacing.xs.clamp(0.0, pitch / 2);
    final width = (size.width - (count - 1) * gap) / count;
    final radius = Radius.circular(size.height / 2);
    final track = Paint()..color = color.withValues(alpha: .3);
    final fill = Paint()..color = color;
    for (var i = 0; i < count; i++) {
      final position = direction == TextDirection.ltr ? i : count - 1 - i;
      final left = position * (width + gap);
      final segment = Rect.fromLTWH(left, 0, width, size.height);
      final shape = RRect.fromRectAndRadius(segment, radius);
      canvas.drawRRect(shape, i < index ? fill : track);
      if (i == index && progress.value > 0) {
        final fraction = progress.value.clamp(0.0, 1.0);
        final filled = width * fraction;
        final start = direction == TextDirection.ltr
            ? left
            : segment.right - filled;
        canvas
          ..save()
          ..clipRect(Rect.fromLTWH(start, 0, filled, size.height))
          ..drawRRect(shape, fill)
          ..restore();
      }
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) =>
      count != oldDelegate.count ||
      index != oldDelegate.index ||
      progress != oldDelegate.progress ||
      color != oldDelegate.color ||
      direction != oldDelegate.direction;
}
