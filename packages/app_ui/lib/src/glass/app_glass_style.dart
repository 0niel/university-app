import 'package:app_ui/src/colors/colors.dart';
import 'package:app_ui/src/glass/app_glass_role.dart';
import 'package:app_ui/src/glass/app_glass_tone.dart';
import 'package:flutter/painting.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

export 'app_glass_role.dart';
export 'app_glass_tone.dart';

abstract final class AppGlassStyle {
  static const rim = LiquidGlassLight.specular(
    thickness: 1.5,
    sharpness: .22,
    intensity: .45,
  );
  static const glow = LiquidGlassLight.glow(thickness: 4, intensity: .05);
  static const floatingRim = LiquidGlassLight.specular(
    thickness: 1.6,
    sharpness: .3,
    intensity: .65,
  );
  static const _darkFloatingRim = LiquidGlassLight.specular(
    thickness: .6,
    sharpness: .08,
    intensity: .12,
  );
  static const _noRim = LiquidGlassLight.specular(thickness: 0, intensity: 0);
  static const _noGlow = LiquidGlassLight.glow(thickness: 0, intensity: 0);

  static LiquidGlassStyle surface({
    required AppColors colors,
    required double radius,
    required AppGlassTone tone,
    required bool highContrast,
    AppGlassRole role = AppGlassRole.content,
    Color? tint,
    Color? baseColor,
    bool selected = false,
  }) {
    final base =
        baseColor ??
        (selected
            ? colors.tint
            : tone == AppGlassTone.accent
            ? colors.tintOf(tint ?? colors.accent, .13)
            : colors.surface);
    final (opacity, blur, refraction, band) = switch (role) {
      AppGlassRole.content => (colors.isDark ? .94 : .97, 0.0, 1.0, 0.0),
      AppGlassRole.control => (
        colors.isDark ? .92 : .94,
        0.0,
        colors.isDark ? 1.006 : 1.019,
        colors.isDark ? 4.0 : 12.0,
      ),
      AppGlassRole.pinned => (colors.isDark ? .94 : .96, 6.0, 1.0, 0.0),
      AppGlassRole.navigation => (
        colors.isDark ? .95 : .96,
        0.0,
        colors.isDark ? 1.004 : 1.016,
        colors.isDark ? 4.0 : 12.0,
      ),
      AppGlassRole.overlay => (
        colors.isDark ? .97 : .98,
        0.0,
        colors.isDark ? 1.003 : 1.012,
        colors.isDark ? 3.0 : 12.0,
      ),
      AppGlassRole.sheet => (colors.isDark ? .96 : .97, 6.0, 1.0, 0.0),
    };
    return LiquidGlassStyle(
      shape: LiquidGlassShape.roundedRectangle(cornerRadius: radius),
      specular: switch (role) {
        AppGlassRole.pinned || AppGlassRole.sheet => _noRim,
        AppGlassRole.content => rim,
        AppGlassRole.control ||
        AppGlassRole.navigation ||
        AppGlassRole.overlay =>
          highContrast
              ? rim
              : colors.isDark
              ? _darkFloatingRim
              : floatingRim,
      },
      glow: colors.isDark ? _noGlow : glow,
      color: base.withValues(
        alpha: highContrast ? 1 : opacity,
      ),
      blur: highContrast ? 0 : blur,
      refractionIndex: refraction,
      refractionWidth: band,
      liteGlass:
          highContrast ||
          role == AppGlassRole.content ||
          role == AppGlassRole.pinned ||
          role == AppGlassRole.sheet,
    );
  }
}
