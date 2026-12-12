import 'package:app_ui/app_ui.dart';
import 'package:app_ui/src/glass/app_glass_renderer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as renderer;

void main() {
  test('floating optics and pinned frost follow their material roles', () {
    for (final colors in [AppColors.light, AppColors.dark]) {
      LiquidGlassStyle material(AppGlassRole role) => AppGlassStyle.surface(
        colors: colors,
        radius: 28,
        tone: AppGlassTone.regular,
        highContrast: false,
        role: role,
      );
      final control = material(AppGlassRole.control);
      final navigation = material(AppGlassRole.navigation);
      final pinned = material(AppGlassRole.pinned);
      final overlay = material(AppGlassRole.overlay);
      expect(pinned.liteGlass, isTrue);
      expect(pinned.refractionIndex, 1);
      expect(pinned.refractionWidth, 0);
      expect(pinned.blur, greaterThan(0));
      expect(navigation.blur, inInclusiveRange(3, 6));
      expect(control.blur, 0);
      expect(pinned.color.a, greaterThanOrEqualTo(.9));
      expect(pinned.specular!.thickness, 0);
      expect(pinned.specular!.intensity, 0);
      expect(control.liteGlass, isFalse);
      expect(
        control.refractionIndex,
        colors.isDark
            ? inExclusiveRange(1, 1.015)
            : inExclusiveRange(1.015, 1.02),
      );
      expect(navigation.refractionIndex, greaterThan(control.refractionIndex));
      expect(navigation.refractionIndex, greaterThan(overlay.refractionIndex));
      expect(overlay.refractionIndex, greaterThan(1));
      expect(navigation.color.a, inExclusiveRange(.65, .76));
      expect(overlay.color.a, greaterThanOrEqualTo(.9));
      expect(overlay.color.a, greaterThan(navigation.color.a));
      expect(navigation.color.a, lessThan(control.color.a));
      expect(
        AppGlassStyle.floatingRim.intensity,
        greaterThan(AppGlassStyle.rim.intensity),
      );
      for (final role in [
        AppGlassRole.control,
        AppGlassRole.navigation,
        AppGlassRole.overlay,
      ]) {
        final surface = material(role);
        if (colors.isDark) {
          expect(
            surface.specular!.intensity,
            inExclusiveRange(0, AppGlassStyle.rim.intensity),
          );
          expect(
            surface.specular!.thickness,
            inExclusiveRange(0, AppGlassStyle.rim.thickness),
          );
          expect(surface.glow!.thickness, 0);
          expect(surface.refractionWidth, inInclusiveRange(6, 12));
        } else {
          expect(surface.specular, AppGlassStyle.floatingRim);
          expect(surface.refractionWidth, inInclusiveRange(8, 12));
        }
        expect(surface.blur, inInclusiveRange(0, 8));
        final accessible = AppGlassStyle.surface(
          colors: colors,
          radius: 28,
          tone: AppGlassTone.regular,
          highContrast: true,
          role: role,
        );
        expect(accessible.liteGlass, isTrue);
        expect(accessible.color.a, greaterThan(.97));
        expect(accessible.specular, AppGlassStyle.rim);
      }
    }
  });

  for (final dark in [false, true]) {
    testWidgets('floating glass controls retain input and actions, '
        'dark=$dark', (
      tester,
    ) async {
      var glass = true;
      var taps = 0;
      late StateSetter update;
      final input = TextEditingController();
      final focus = FocusNode();
      addTearDown(input.dispose);
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return MaterialApp(
              theme: AppTheme.generateTheme(
                dark ? AppColors.dark : AppColors.light,
                dark ? Brightness.dark : Brightness.light,
                glassEnabled: glass,
              ),
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 300,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppSearchField(
                          controller: input,
                          focusNode: focus,
                          tone: AppSearchFieldTone.glass,
                        ),
                        Row(
                          children: [
                            AppButton.glass(
                              label: 'Campus',
                              onPressed: () => taps++,
                            ),
                            AppIconButton(
                              icon: const Icon(Icons.map),
                              tone: AppIconButtonTone.glass,
                              onPressed: () => taps++,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
      await tester.pumpAndSettle();
      final lenses = find.byType(AppGlassRenderer);
      expect(lenses, findsNWidgets(3));
      expect(find.byType(LiquidGlassLens), findsNothing);
      final layers = tester.widgetList<renderer.LiquidGlassLayer>(
        find.byType(renderer.LiquidGlassLayer),
      );
      expect(layers, hasLength(3));
      for (final layer in layers) {
        expect(layer.fake, isFalse);
        expect(layer.settings.refractionAmount, greaterThan(0));
        expect(layer.settings.refractionHeight, greaterThan(0));
      }
      for (final lens in tester.widgetList<AppGlassRenderer>(lenses)) {
        expect(lens.style.liteGlass, isFalse);
        expect(lens.style.refractionIndex, greaterThan(1));
        expect(lens.style.refractionIndex, lessThan(1.02));
        expect(
          lens.style.refractionWidth,
          dark ? inExclusiveRange(0, 8) : inInclusiveRange(8, 16),
        );
        expect(lens.style.color.a, inInclusiveRange(.72, .82));
        if (dark) {
          expect(
            lens.style.specular!.intensity,
            lessThan(AppGlassStyle.rim.intensity),
          );
          expect(lens.style.glow!.thickness, 0);
        } else {
          expect(lens.style.specular, AppGlassStyle.floatingRim);
          expect(lens.style.glow, AppGlassStyle.glow);
        }
        expect(lens.style.blur, lessThanOrEqualTo(8));
      }
      await tester.enterText(find.byType(EditableText), 'A-101');
      await tester.pumpAndSettle();
      final element = tester.element(find.byType(EditableText));
      final bounds = tester.getRect(find.byType(AppSearchField));
      for (final next in [false, true]) {
        update(() => glass = next);
        await tester.pumpAndSettle();
        expect(tester.element(find.byType(EditableText)), same(element));
        expect(tester.getRect(find.byType(AppSearchField)), bounds);
        expect(input.text, 'A-101');
        expect(focus.hasFocus, isTrue);
        expect(lenses, next ? findsNWidgets(3) : findsNothing);
      }

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Campus')),
      );
      await tester.pump(const Duration(milliseconds: 80));
      for (final match in lenses.evaluate()) {
        var ancestor = match.renderObject;
        while (ancestor != null) {
          if (ancestor is RenderOpacity) expect(ancestor.opacity, 1);
          if (ancestor is RenderAnimatedOpacity) {
            expect(ancestor.opacity.value, 1);
          }
          ancestor = ancestor.parent;
        }
      }
      await gesture.up();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(AppIconButton));
      expect(taps, 2);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    for (final highContrast in [false, true]) {
      testWidgets(
        'scrolling glass stays legible without filters, $dark/$highContrast',
        (
          tester,
        ) async {
          final colors = dark ? AppColors.dark : AppColors.light;
          final controller = TextEditingController(text: '101');
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            MaterialApp(
              theme: dark ? AppTheme.darkTheme : AppTheme.lightTheme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(highContrast: highContrast),
                child: child!,
              ),
              home: ListView(
                children: [
                  const Center(
                    child: RepaintBoundary(
                      key: Key('capture'),
                      child: SizedBox(
                        width: 200,
                        height: 48,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: ColoredBox(color: Colors.black),
                                ),
                                Expanded(
                                  child: ColoredBox(color: Colors.white),
                                ),
                              ],
                            ),
                            AppGlassBatch.controls(
                              child: AppGlassSurface(
                                role: AppGlassRole.control,
                                child: SizedBox.expand(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Material(
                    child: AppSearchField(
                      controller: controller,
                      tone: AppSearchFieldTone.glass,
                    ),
                  ),
                ],
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(AppGlassRenderer), findsNothing);
          expect(find.byType(renderer.LiquidGlassLayer), findsNothing);
          expect(tester.layers.whereType<BackdropFilterLayer>(), isEmpty);
          final capture = tester.renderObject<RenderRepaintBoundary>(
            find.byKey(const Key('capture')),
          );
          final pixels = (await tester.runAsync(() async {
            final image = await capture.toImage();
            try {
              final bytes = (await image.toByteData())!;
              Color sample(int x, [int y = 24]) {
                final offset = (y * image.width + x) * 4;
                return Color.fromARGB(
                  255,
                  bytes.getUint8(offset),
                  bytes.getUint8(offset + 1),
                  bytes.getUint8(offset + 2),
                );
              }

              return [sample(40), sample(160), sample(40, 0)];
            } finally {
              image.dispose();
            }
          }))!;
          double contrast(Color a, Color b) {
            final luminances = [a.computeLuminance(), b.computeLuminance()]
              ..sort();
            return (luminances.last + .05) / (luminances.first + .05);
          }

          if (highContrast) {
            expect(contrast(pixels[0], pixels[2]), greaterThan(3));
          } else {
            expect(pixels[1].r - pixels[0].r, inInclusiveRange(.16, .26));
          }
          for (final pixel in pixels.take(2)) {
            expect(contrast(pixel, colors.ink), greaterThan(4.5));
          }
          await tester.enterText(find.byType(EditableText), '102');
          expect(controller.text, '102');
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('high contrast keeps an opaque readable glass fallback', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const MediaQuery(
          data: MediaQueryData(highContrast: true),
          child: Scaffold(
            body: Column(
              children: [
                AppGlassSurface(child: SizedBox(width: 100, height: 40)),
                AppGlassHighlight(child: SizedBox(width: 100, height: 40)),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final lenses = tester.widgetList<LiquidGlassLite>(
      find.byType(LiquidGlassLite),
    );
    expect(lenses, hasLength(1));
    for (final lens in lenses) {
      expect(lens.color!.a, greaterThan(.97));
      expect(lens.specular, AppGlassStyle.rim);
      expect(lens.glow!.thickness, 0);
    }
    expect(lenses.single.blur, 0);
    expect(
      find.descendant(
        of: find.byType(AppGlassSurface),
        matching: find.byType(LiquidGlassLite),
      ),
      findsNothing,
    );
    final highlight = lenses.single.color!;
    expect(highlight.withValues(alpha: 1), AppColors.dark.tint);
    expect(tester.takeException(), isNull);
  });
}
