import 'package:app_ui/src/colors/colors.dart';
import 'package:flutter/widgets.dart';

class AppPulseDot extends StatefulWidget {
  const AppPulseDot({super.key, this.size = 12, this.color});

  final double size;
  final Color? color;

  @override
  State<AppPulseDot> createState() => _AppPulseDotState();
}

class _AppPulseDotState extends State<AppPulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);
    if (reduceMotion || !TickerMode.valuesOf(context).enabled) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.colors.accent;
    final reduceMotion =
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
        (MediaQuery.maybeAccessibleNavigationOf(context) ?? false);

    if (reduceMotion) {
      return SizedBox.square(
        dimension: widget.size,
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );
    }

    final pulseSize = widget.size * _PulsePainter.diameterScale;
    return SizedBox.square(
      dimension: widget.size,
      child: OverflowBox(
        minWidth: pulseSize,
        maxWidth: pulseSize,
        minHeight: pulseSize,
        maxHeight: pulseSize,
        child: RepaintBoundary(
          child: CustomPaint(painter: _PulsePainter(color, _controller)),
        ),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.color, this.phase) : super(repaint: phase);

  static const diameterScale = 1.4;

  final Color color;
  final Animation<double> phase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / (2 * diameterScale);
    final wave = 1 - (phase.value * 2 - 1).abs();
    final paint = Paint()
      ..color = color.withValues(alpha: color.a * .6 * (1 - wave));
    canvas
      ..drawCircle(center, radius * (1 + (diameterScale - 1) * wave), paint)
      ..drawCircle(center, radius, paint..color = color);
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) =>
      color != oldDelegate.color || phase != oldDelegate.phase;
}
