import 'package:app_ui/app_ui.dart';
import 'package:app_ui/src/glass/app_glass_renderer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../../kit_harness.dart';

void main() {
  const items = [
    NinjaBottomBarItem(icon: AppLineIconWidget(AppLineIcon.home), label: 'Дом'),
    NinjaBottomBarItem(
      icon: AppLineIconWidget(AppLineIcon.calendar),
      label: 'Пары',
      hasBadge: true,
    ),
    NinjaBottomBarItem(
      icon: AppLineIconWidget(AppLineIcon.map),
      label: 'Карта',
    ),
    NinjaBottomBarItem(
      icon: AppLineIconWidget(AppLineIcon.services),
      label: 'Сервисы',
    ),
    NinjaBottomBarItem(
      icon: AppLineIconWidget(AppLineIcon.user),
      label: 'Я',
      hasBadge: true,
    ),
  ];

  Widget host(Widget child) => wrapKit(SizedBox(width: 390, child: child));

  List<AnimatedContainer> circles(WidgetTester tester) => tester
      .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
      .toList();

  group('NinjaBottomBar', () {
    for (final direction in TextDirection.values) {
      testWidgets(
        'selection moves without repainting its backdrop in $direction',
        (tester) async {
          var index = 0;
          var backdropPaints = 0;
          late StateSetter update;
          await tester.pumpWidget(
            host(
              Directionality(
                textDirection: direction,
                child: StatefulBuilder(
                  builder: (context, setState) {
                    update = setState;
                    return CustomPaint(
                      painter: _PaintCounter(() => backdropPaints++),
                      child: NinjaBottomBar(
                        items: items,
                        currentIndex: index,
                        onSelected: (_) {},
                      ),
                    );
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final lens = find.byType(AppGlassRenderer);
          expect(lens, findsOneWidget);
          expect(
            LiquidGlassBatch.backdropIdOf(tester.element(lens)),
            isNotNull,
          );
          final selection = find.byKey(
            const ValueKey('navigation-selection'),
          );
          final start = tester.getCenter(selection);
          update(() => index = 4);
          await tester.pump();
          final initialPaints = backdropPaints;
          await tester.pump(const Duration(milliseconds: 120));
          final middle = tester.getCenter(selection);
          await tester.pump(const Duration(milliseconds: 240));
          final end = tester.getCenter(selection);
          expect(
            middle.dx,
            inExclusiveRange(
              start.dx < end.dx ? start.dx : end.dx,
              start.dx > end.dx ? start.dx : end.dx,
            ),
          );
          expect(
            end.dx,
            closeTo(tester.getCenter(find.bySemanticsLabel('Я')).dx, .01),
          );
          expect(backdropPaints, initialPaints);
          expect(tester.takeException(), isNull);
        },
      );
    }

    for (final scale in [1.0, 2.0]) {
      testWidgets('flat bar labels, hit targets and safe area at ${scale}x', (
        tester,
      ) async {
        late double extent;
        var selection = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.generateTheme(
              AppColors.light,
              Brightness.light,
              glassEnabled: false,
            ),
            home: Center(
              child: MediaQuery(
                data: MediaQueryData(
                  padding: const EdgeInsets.only(bottom: 24),
                  textScaler: TextScaler.linear(scale),
                ),
                child: SizedBox(
                  width: 320,
                  child: Builder(
                    builder: (context) {
                      extent = NinjaBottomBar.extentOf(context);
                      return NinjaBottomBar(
                        items: items,
                        currentIndex: selection,
                        onSelected: (index) => selection = index,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        expect(tester.getSize(find.byType(NinjaBottomBar)).height, extent);
        if (scale == 1) expect(extent, 64 + 24);
        expect(find.byType(AppGlassSurface), findsNothing);
        expect(
          find.byKey(const ValueKey('navigation-selection')),
          findsNothing,
        );
        for (final item in items) {
          expect(find.text(item.label), findsOneWidget);
          final target = tester.getSize(find.bySemanticsLabel(item.label));
          expect(target.width, greaterThanOrEqualTo(44));
          expect(target.height, greaterThanOrEqualTo(44));
        }
        expect(kitStyleOf(tester, 'Дом')?.color, kitColors.accent);
        expect(kitStyleOf(tester, 'Карта')?.color, kitColors.muted);
        await tester.tap(find.text('Карта'));
        expect(selection, 2);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('keeps the glass bar compact with one moving selection', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          NinjaBottomBar(items: items, currentIndex: 1, onSelected: (_) {}),
        ),
      );

      final pill = find.byType(AppGlassSurface);
      expect(tester.getSize(pill).height, AppControlSize.bottomBar);
      expect(find.byType(AppGlassHighlight), findsNothing);
      expect(
        find.byKey(const ValueKey('navigation-selection')),
        findsOneWidget,
      );

      final all = circles(tester);
      expect(all, hasLength(5));
      expect(all.first.constraints?.maxWidth, AppControlSize.navCircle);
      expect(
        (all[1].decoration! as BoxDecoration).color,
        const Color(0x00000000),
      );
      expect(
        (all[0].decoration! as BoxDecoration).color,
        const Color(0x00000000),
      );
    });

    testWidgets('reserves 84px without an opaque canvas behind glass', (
      tester,
    ) async {
      late BuildContext captured;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) {
              captured = context;
              return NinjaBottomBar(
                items: items,
                currentIndex: 0,
                onSelected: (_) {},
              );
            },
          ),
        ),
      );

      final boxes = tester.widgetList<DecoratedBox>(
        find.descendant(
          of: find.byType(NinjaBottomBar),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        boxes.where(
          (box) => (box.decoration as BoxDecoration).color == kitColors.canvas,
        ),
        isEmpty,
      );
      expect(NinjaBottomBar.extentOf(captured), 84);
      expect(tester.getSize(find.byType(NinjaBottomBar)).height, 84);
    });

    testWidgets('badge dots stay visible on the translucent selection', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          NinjaBottomBar(items: items, currentIndex: 1, onSelected: (_) {}),
        ),
      );

      final dots = tester
          .widgetList<DecoratedBox>(find.byType(DecoratedBox))
          .where(
            (box) =>
                box.child is SizedBox && (box.child! as SizedBox).width == 7,
          )
          .map((box) => (box.decoration as BoxDecoration).color)
          .toList();
      expect(dots, [kitColors.accent, kitColors.accent]);
    });

    testWidgets('icons retain contrast on glass and taps select', (
      tester,
    ) async {
      int? picked;
      await tester.pumpWidget(
        host(
          NinjaBottomBar(
            items: items,
            currentIndex: 1,
            onSelected: (index) => picked = index,
          ),
        ),
      );

      final themes = tester
          .widgetList<IconTheme>(
            find.descendant(
              of: find.byType(AnimatedContainer),
              matching: find.byType(IconTheme),
            ),
          )
          .map((theme) => theme.data)
          .toList();
      expect(themes[1].color, kitColors.ink);
      expect(themes[0].color, kitColors.muted);
      expect(themes[0].size, 23);

      await tester.tap(find.bySemanticsLabel('Карта'));
      expect(picked, 2);
    });

    testWidgets('viewport reserves the inset in MediaQuery padding', (
      tester,
    ) async {
      late double bottom;
      late double extent;
      await tester.pumpWidget(
        host(
          NinjaBottomBarViewport(
            bottomInset: 102,
            child: Builder(
              builder: (context) {
                bottom = MediaQuery.paddingOf(context).bottom;
                extent = NinjaBottomBar.extentOf(context);
                return const SizedBox();
              },
            ),
          ),
        ),
      );
      expect(bottom, 102);
      expect(extent, 102);
      expect(AppBottomBar, NinjaBottomBar);
      expect(AppBottomBarItem, NinjaBottomBarItem);
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'outside extent matches the bar with safe area at ${scale}x',
        (
          tester,
        ) async {
          late double extent;
          await tester.pumpWidget(
            host(
              MediaQuery(
                data: MediaQueryData(
                  padding: const EdgeInsets.only(bottom: 34),
                  viewPadding: const EdgeInsets.only(bottom: 34),
                  textScaler: TextScaler.linear(scale),
                ),
                child: Builder(
                  builder: (context) {
                    extent = AppBottomBar.extentOf(context);
                    return NinjaBottomBar(
                      items: items,
                      currentIndex: 0,
                      onSelected: (_) {},
                    );
                  },
                ),
              ),
            ),
          );
          expect(extent, scale == 1 ? 118 : 130);
          expect(tester.getSize(find.byType(NinjaBottomBar)).height, extent);
          expect(tester.takeException(), isNull);
        },
      );
    }

    testWidgets('viewport extent updates without adding another bar height', (
      tester,
    ) async {
      late StateSetter update;
      late double extent;
      var inset = 136.0;
      await tester.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return NinjaBottomBarViewport(
                bottomInset: inset,
                child: Builder(
                  builder: (context) {
                    extent = AppBottomBar.extentOf(context);
                    return const SizedBox();
                  },
                ),
              );
            },
          ),
        ),
      );
      expect(extent, 136);
      update(() => inset = 148);
      await tester.pump();
      expect(extent, 148);
      expect(tester.takeException(), isNull);
    });
  });

  group('NinjaTextBottomBar', () {
    testWidgets('highlights the current label with an accent pill', (
      tester,
    ) async {
      int? picked;
      await tester.pumpWidget(
        host(
          NinjaTextBottomBar(
            labels: const ['День', 'Неделя', 'Месяц'],
            currentIndex: 0,
            onSelected: (index) => picked = index,
          ),
        ),
      );

      final tabs = circles(tester);
      expect((tabs[0].decoration! as BoxDecoration).color, kitColors.accent);
      expect(kitStyleOf(tester, 'День')?.color, kitColors.onAccent);
      expect(kitStyleOf(tester, 'Неделя')?.color, kitColors.muted);
      await tester.tap(find.text('Месяц'));
      expect(picked, 2);
    });
  });
}

class _PaintCounter extends CustomPainter {
  const _PaintCounter(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) {
    onPaint();
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.red);
  }

  @override
  bool shouldRepaint(_PaintCounter oldDelegate) => false;
}
