import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rtu_mirea_app/home/cubit/home_stories_cubit.dart';
import 'package:rtu_mirea_app/home/view/home_dashboard_content.dart';
import 'package:rtu_mirea_app/home/view/widgets/home_greeting.dart';
import 'package:rtu_mirea_app/home/view/widgets/home_hero.dart';
import 'package:rtu_mirea_app/home/view/widgets/home_stories_rail.dart';
import 'package:rtu_mirea_app/home/view/widgets/home_week_pills.dart';
import 'package:rtu_mirea_app/teacher_account/cubit/account_persona_cubit.dart';
import 'package:rtu_mirea_app/teacher_account/widgets/teacher_account_shortcut.dart';

import '../../gallery/home_dashboard_fixture.dart';
import '../../helpers/pump_app.dart';

class _Account extends MockCubit<AccountPersonaState>
    implements AccountPersonaCubit {}

void main() {
  testWidgets('scrolled dashboard stays below the status bar', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    tester.view.padding = const FakeViewPadding(top: 36);
    await tester.pumpApp(
      Scaffold(body: homeDashboardFixture(controller: controller)),
      size: const Size(390, 844),
    );
    controller.jumpTo(120);
    await tester.pumpAndSettle();
    final list = tester.renderObject(find.byType(ListView).first);
    bool hitsList(double y) => tester
        .hitTestOnBinding(Offset(180, y))
        .path
        .any((entry) => entry.target == list);
    expect(hitsList(20), isFalse);
    expect(hitsList(56), isTrue);
    expect(controller.offset, 120);
  });

  testWidgets('marking a story seen preserves the schedule subtree', (
    tester,
  ) async {
    final controller = ScrollController();
    final stories = HomeStoriesCubit();
    addTearDown(controller.dispose);
    addTearDown(stories.close);
    final now = DateTime(2026, 9, 1, 11, 22);
    await tester.pumpApp(
      Scaffold(
        body: homeDashboardFixture(
          controller: controller,
          clock: now,
          child: BlocProvider<HomeStoriesCubit>.value(
            value: stories,
            child: HomeDashboardContent(
              now: now,
              selectedDay: now,
              scrollController: controller,
              searchKey: GlobalKey(),
              onSelectedDay: (_) {},
              onRetry: () {},
            ),
          ),
        ),
      ),
      size: const Size(390, 844),
    );
    await tester.pump();
    final week = tester.widget<HomeWeekPills>(find.byType(HomeWeekPills));
    expect(
      tester
          .widget<HomeStoriesRail>(find.byType(HomeStoriesRail))
          .seenSourceIds,
      isEmpty,
    );
    stories.markSeen('mirea');
    await tester.pump();
    expect(
      tester.widget<HomeWeekPills>(find.byType(HomeWeekPills)),
      same(week),
    );
    expect(
      tester
          .widget<HomeStoriesRail>(find.byType(HomeStoriesRail))
          .seenSourceIds,
      contains('mirea'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('teacher home keeps common content and offers its cabinet', (
    tester,
  ) async {
    final account = _Account();
    when(() => account.state).thenReturn(
      const AccountPersonaState(
        persona: AccountPersona(
          role: AccountRole.teacher,
          teacherId: 'teacher-id',
          teacherName: 'Иванов Иван Иванович',
          teacherAvailable: true,
        ),
        loaded: true,
      ),
    );
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpApp(
      BlocProvider<AccountPersonaCubit>.value(
        value: account,
        child: Scaffold(body: homeDashboardFixture(controller: controller)),
      ),
      size: const Size(390, 844),
    );
    await tester.pump();
    expect(
      tester.widget<HomeGreeting>(find.byType(HomeGreeting)).name,
      'Преподаватель',
    );
    expect(find.byType(TeacherAccountShortcut), findsOneWidget);
    expect(find.text('Иванов Иван Иванович'), findsOneWidget);
    expect(find.text('Ваш кабинет'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('full dashboard remains scrollable at 320px and 200% text', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpApp(
      Scaffold(body: homeDashboardFixture(controller: controller)),
      size: const Size(320, 844),
      textScaler: const TextScaler.linear(2),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard week pager receives edge swipes at 200% text', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final controller = ScrollController();
    addTearDown(controller.dispose);
    DateTime? selected;
    await tester.pumpApp(
      Scaffold(
        body: homeDashboardFixture(
          controller: controller,
          onSelectedDay: (value) => selected = value,
        ),
      ),
      size: const Size(320, 900),
      textScaler: const TextScaler.linear(2),
    );
    await tester.pump();
    final weeks = find.byType(HomeWeekPills);
    await tester.scrollUntilVisible(
      weeks,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final pager = find.descendant(of: weeks, matching: find.byType(PageView));
    final viewport = tester.getRect(pager);
    expect(viewport.left, 0);
    expect(viewport.right, 320);
    final today = tester.widget<HomeWeekPills>(weeks).days;
    await tester.flingFrom(
      Offset(318, viewport.center.dy),
      const Offset(-250, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(selected, isNotNull);
    expect(selected!.isAfter(today.last), isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final loading in [true, false]) {
    testWidgets(
      '${loading ? 'loading' : 'no schedule'} never claims a free day',
      (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpApp(
          Scaffold(
            body: homeDashboardFixture(
              controller: controller,
              loading: loading,
              noSchedule: !loading,
            ),
          ),
          size: const Size(390, 844),
        );
        await tester.pump();
        expect(find.byType(HomeHero), findsNothing);
        expect(find.text('Сегодня пар нет'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
