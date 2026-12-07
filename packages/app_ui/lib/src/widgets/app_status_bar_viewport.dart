import 'package:flutter/widgets.dart';

class AppStatusBarViewport extends StatelessWidget {
  const AppStatusBarViewport({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.paddingOf(context).top;
    if (inset == 0) return child;
    return ClipRect(clipper: _StatusBarClipper(inset), child: child);
  }
}

class _StatusBarClipper extends CustomClipper<Rect> {
  const _StatusBarClipper(this.inset);

  final double inset;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(0, inset, size.width, size.height);

  @override
  bool shouldReclip(_StatusBarClipper oldClipper) => inset != oldClipper.inset;
}
