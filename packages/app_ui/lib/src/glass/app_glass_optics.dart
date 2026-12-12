import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as renderer;

abstract final class AppGlassOptics {
  static final renderer.LiquidGlassSettings _light =
      renderer.LiquidGlassSettings.ios27RegularLight().copyWith(
        refractionHeight: 8,
        refractionAmount: 16,
        highlight: .42,
        contourStrength: .28,
        bevelShadowStrength: .025,
      );

  static final renderer.LiquidGlassSettings _dark =
      renderer.LiquidGlassSettings.ios27RegularDark().copyWith(
        refractionHeight: 7,
        refractionAmount: 12,
        highlight: .28,
        contourStrength: .22,
        bevelShadowStrength: .018,
      );

  static renderer.LiquidGlassSettings settingsFor(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;

  static Color tintFor(Color color, Brightness brightness) => color.withValues(
    alpha: color.a <= .3
        ? color.a
        : color.a * (brightness == Brightness.dark ? .98 : .96),
  );
}
