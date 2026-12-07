import 'package:app_ui/app_ui.dart';
import 'package:flutter/material.dart';

class MiniAppIconTile extends StatelessWidget {
  const MiniAppIconTile({
    required this.emoji,
    required this.accent,
    super.key,
    this.iconUrl,
    this.size = 44,
  });

  final String emoji;
  final Color accent;
  final String? iconUrl;
  final double size;

  static Color resolveAccent(String value, {required Color fallback}) {
    final hex = value.replaceFirst('#', '');
    if (hex.length != 6) return fallback;
    final rgb = int.tryParse(hex, radix: 16);
    return rgb == null ? fallback : Color(0xff000000 | rgb);
  }

  @override
  Widget build(BuildContext context) {
    final symbol = emoji.trim();
    final radius = size * .25;
    final fill = context.colors.tintOf(accent, .72);
    final fallback = AppIconTile(
      size: size,
      radius: radius,
      background: fill,
      icon: AppLineIcon.grid,
      foreground: ThemeData.estimateBrightnessForColor(fill) == Brightness.dark
          ? Colors.white
          : Colors.black,
      child: symbol.isEmpty
          ? null
          : Text(
              symbol,
              textScaler: TextScaler.noScaling,
              maxLines: 1,
              style: AppText.sans(size * .59, FontWeight.w400, height: 1),
            ),
    );
    final url = iconUrl?.trim();
    if (url == null || url.isEmpty) return fallback;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.host.isEmpty ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      return fallback;
    }
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).ceil();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image(
        width: size,
        height: size,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        image: ResizeImage(
          NetworkImage(url),
          width: pixels,
          height: pixels,
          policy: ResizeImagePolicy.fit,
        ),
        frameBuilder: (_, child, frame, synchronous) =>
            synchronous || frame != null ? child : fallback,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}
