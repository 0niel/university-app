import 'package:flutter/widgets.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as renderer;

abstract final class AppGlassOptics {
  static final renderer.LiquidGlassSettings _light =
      renderer.LiquidGlassSettings.ios27RegularLight(
        frost: 0,
      ).copyWith(
        refractionHeight: 8,
        refractionAmount: 16,
        highlight: .35,
        contourStrength: .24,
        bevelShadowStrength: 0,
      );

  static final renderer.LiquidGlassSettings _dark =
      renderer.LiquidGlassSettings.ios27RegularDark(
        frost: 0,
      ).copyWith(
        refractionHeight: 5,
        refractionAmount: 8,
        highlight: .10,
        contourStrength: .12,
        bevelShadowStrength: .008,
      );

  static renderer.LiquidGlassSettings settingsFor(Brightness brightness) =>
      brightness == Brightness.dark ? _dark : _light;

  static Color tintFor(Color color, Brightness brightness) => color.withValues(
    alpha: color.a <= .3
        ? color.a
        : color.a * (brightness == Brightness.dark ? .98 : .96),
  );
}
