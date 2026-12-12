import 'package:app_ui/app_ui.dart';
import 'package:app_ui/src/glass/app_glass_backend.dart';
import 'package:app_ui/src/glass/app_glass_renderer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart' as renderer;

void main() {
  setUp(() => AppGlassBackend.compositingOverride = true);
  tearDown(AppGlassBackend.reset);

  test('Android without shader filters skips GPU warmup', () async {
    AppGlassBackend.capabilityProbeOverride = () =>
        fail('Unexpected GPU probe');
    await AppGlass.warmUp();
  });

  for (final colors in [AppColors.light, AppColors.dark]) {
    testWidgets(
      'Android fallback transmits a scrolling backdrop, dark=${colors.isDark}',
      (
        tester,
      ) async {
        final scroll = ScrollController();
        final input = TextEditingController();
        final enabled = ValueNotifier(true);
        addTearDown(scroll.dispose);
        addTearDown(input.dispose);
        addTearDown(enabled.dispose);
        const sampleKeys = [
          'selection',
          'control',
          'overlay',
          'pinned',
          'sheet',
        ];
        const sampleSize = SizedBox(width: 200, height: 36);
        var selected = 0;

        await tester.pumpWidget(
          ValueListenableBuilder<bool>(
            valueListenable: enabled,
            builder: (context, glass, child) => MaterialApp(
              theme: AppTheme.generateTheme(
                colors,
                colors.isDark ? Brightness.dark : Brightness.light,
                glassEnabled: glass,
              ),
              home: child,
            ),
            child: Scaffold(
              body: RepaintBoundary(
                key: const Key('capture'),
                child: Stack(
                  children: [
                    ListView(
                      controller: scroll,
                      padding: EdgeInsets.zero,
                      itemExtent: 1000,
                      children: const [
                        ColoredBox(color: Colors.black),
                        ColoredBox(color: Colors.white),
                      ],
                    ),
                    AppGlassBatch(
                      child: AppGlassBatch.controls(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppGlassHighlight(
                              key: Key('selection'),
                              child: sampleSize,
                            ),
                            const AppGlassSurface(
                              key: Key('control'),
                              role: AppGlassRole.control,
                              child: sampleSize,
                            ),
                            const AppPopover(
                              key: Key('overlay'),
                              child: sampleSize,
                            ),
                            const AppPinnedSurface(
                              key: Key('pinned'),
                              elevated: true,
                              child: sampleSize,
                            ),
                            const AppGlassSurface(
                              key: Key('sheet'),
                              role: AppGlassRole.sheet,
                              child: sampleSize,
                            ),
                            AppSearchField(
                              controller: input,
                              tone: AppSearchFieldTone.glass,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: AppBottomBar(
                        items: const [
                          AppBottomBarItem(
                            icon: Icon(Icons.home),
                            label: 'Home',
                          ),
                          AppBottomBarItem(icon: Icon(Icons.map), label: 'Map'),
                        ],
                        currentIndex: 0,
                        onSelected: (value) => selected = value,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final capture = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const Key('capture')),
        );
        final nav = find.byWidgetPredicate(
          (widget) =>
              widget is AppGlassSurface &&
              widget.role == AppGlassRole.navigation,
        );
        final points = [
          for (final key in sampleKeys) tester.getCenter(find.byKey(Key(key))),
          tester.getTopLeft(nav) + const Offset(64, 3),
        ];

        Future<List<Color>> sample() async => (await tester.runAsync(() async {
          final image = await capture.toImage();
          try {
            final bytes = (await image.toByteData())!;
            return points.map((point) {
              final local = capture.globalToLocal(point);
              final offset =
                  (local.dy.floor() * image.width + local.dx.floor()) * 4;
              return Color.fromARGB(
                255,
                bytes.getUint8(offset),
                bytes.getUint8(offset + 1),
                bytes.getUint8(offset + 2),
              );
            }).toList();
          } finally {
            image.dispose();
          }
        }))!;

        final onBlack = await sample();
        scroll.jumpTo(1000);
        await tester.pumpAndSettle();
        final onWhite = await sample();
        for (var i = 0; i < points.length; i++) {
          final transmission = onWhite[i].r - onBlack[i].r;
          expect(
            transmission,
            switch (i) {
              0 || 1 || 5 => inExclusiveRange(.13, .33),
              _ => inExclusiveRange(.05, .13),
            },
            reason: 'surface $i',
          );
          for (final pixel in [onWhite[i], onBlack[i]]) {
            final luminances = [
              pixel.computeLuminance(),
              colors.ink.computeLuminance(),
            ]..sort();
            expect(
              (luminances.last + .05) / (luminances.first + .05),
              greaterThan(4.5),
            );
          }
        }

        final editor = find.byType(EditableText);
        final before = tester.element(editor);
        await tester.enterText(editor, '101');
        for (final value in [false, true]) {
          enabled.value = value;
          await tester.pumpAndSettle();
          expect(find.byType(AppGlassRenderer), findsNothing);
          expect(find.byType(renderer.LiquidGlassLayer), findsNothing);
          expect(find.byType(LiquidGlassLite), findsNothing);
          expect(find.byType(LiquidGlassBatch), findsNothing);
          expect(tester.layers.whereType<BackdropFilterLayer>(), isEmpty);
          expect(tester.element(editor), same(before));
          expect(input.text, '101');
        }
        await tester.tap(find.bySemanticsLabel('Map'));
        expect(selected, 1);
      },
    );
  }
}
