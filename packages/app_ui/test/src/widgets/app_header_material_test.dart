import 'package:app_ui/app_ui.dart';
import 'package:app_ui/src/glass/app_glass_renderer.dart';
import 'package:app_ui/src/widgets/app_control_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../kit_harness.dart';

void main() {
  for (final inner in [false, true]) {
    testWidgets(
      'plain header keeps geometry and keyboard access, inner=$inner',
      (tester) async {
        var backs = 0;
        var taps = 0;
        Widget view({required bool glassEnabled}) => wrapKit(
          Theme(
            data: AppTheme.generateTheme(
              AppColors.light,
              Brightness.light,
              glassEnabled: glassEnabled,
            ),
            child: SizedBox(
              width: 320,
              child: inner
                  ? AppInnerHeader(
                      title: 'Сервисы',
                      onBack: () => backs++,
                      backSemanticsLabel: 'Назад',
                      actions: [
                        AppHeaderAction(
                          icon: AppLineIcon.tune,
                          semanticsLabel: 'Настройки',
                          onTap: () => taps++,
                        ),
                      ],
                    )
                  : AppScreenHeader(
                      title: 'Сервисы',
                      actions: [
                        AppHeaderAction(
                          icon: AppLineIcon.tune,
                          semanticsLabel: 'Настройки',
                          onTap: () => taps++,
                        ),
                      ],
                    ),
            ),
          ),
        );

        await tester.pumpWidget(view(glassEnabled: true));
        await tester.pumpAndSettle();
        expect(find.byType(AppGlassSurface), findsNothing);
        expect(find.byType(AppGlassRenderer), findsNothing);
        final controls = tester.widgetList<AppControlSurface>(
          find.byType(AppControlSurface),
        );
        expect(controls.length, inner ? 2 : 1);
        expect(
          controls.every((control) => control.color == Colors.transparent),
          isTrue,
        );
        expect(
          controls.every(
            (control) => control.tone == AppControlSurfaceTone.quiet,
          ),
          isTrue,
        );
        final icons = tester.widgetList<AppLineIconWidget>(
          find.byType(AppLineIconWidget),
        );
        expect(
          icons.every((icon) => icon.size == 24 && icon.color == kitColors.ink),
          isTrue,
        );
        final action = find.byTooltip('Настройки');
        final bounds = tester.getRect(action);
        expect(bounds.size, const Size.square(48));
        final visual = find.descendant(
          of: action,
          matching: find.byType(AppControlSurface),
        );
        expect(
          tester.getSize(visual),
          const Size.square(AppControlSize.iconButtonCompact),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        if (inner) {
          expect(backs, 1);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
        }
        expect(taps, 1);

        await tester.pumpWidget(view(glassEnabled: false));
        await tester.pumpAndSettle();
        expect(find.byType(AppGlassRenderer), findsNothing);
        expect(tester.getRect(action), bounds);
        expect(find.bySemanticsLabel('Настройки'), findsOneWidget);
        await tester.tap(action);
        expect(taps, 2);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
