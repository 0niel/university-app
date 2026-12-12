import 'package:app_ui/app_ui.dart';
import 'package:clock/clock.dart';
import 'package:community_repository/community_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rtu_mirea_app/home/view/home_dashboard_content.dart';
import 'package:rtu_mirea_app/home/view/home_dashboard_page.dart';
import 'package:rtu_mirea_app/home/view/widgets/hero/hero_during.dart';
import 'package:schedule_repository/schedule_repository.dart';

import '../../gallery/home_dashboard_fixture.dart';
import '../../helpers/mocks/mock_schedule_repository.dart';
import '../../helpers/pump_app.dart';

class _Community extends Mock implements CommunityRepository {}

class _Gamification extends Mock implements GamificationRepository {}

void main() {
  testWidgets(
    'home clock skips same-minute rebuilds and catches up on return',
    (
      tester,
    ) async {
      final repository = MockScheduleRepository();
      when(repository.getDeadlines).thenAnswer((_) async => []);
      final community = _Community();
      when(community.readCachedTopTopics).thenAnswer((_) async => null);
      when(community.getTopTopics).thenAnswer(
        (_) async => const TopTopicsResponse(users: [], topics: []),
      );
      final gamification = _Gamification();
      when(gamification.getProfile).thenAnswer(
        (_) async => UserGamificationProfile.empty,
      );
      when(() => gamification.getProfileOverview(any())).thenAnswer(
        (_) async => ProfileOverview.empty,
      );
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final enabled = ValueNotifier(true);
      addTearDown(enabled.dispose);
      var now = DateTime(2026, 9, 1, 11, 22, 10);
      await withClock(Clock(() => now), () async {
        await tester.pumpApp(
          MultiRepositoryProvider(
            providers: [
              RepositoryProvider<ScheduleRepository>.value(value: repository),
              RepositoryProvider<CommunityRepository>.value(value: community),
              RepositoryProvider<GamificationRepository>.value(
                value: gamification,
              ),
            ],
            child: homeDashboardFixture(
              controller: controller,
              child: ValueListenableBuilder(
                valueListenable: enabled,
                child: const HomeDashboardPage(),
                builder: (_, visible, child) =>
                    TickerMode(enabled: visible, child: child!),
              ),
            ),
          ),
          size: const Size(390, 844),
        );
        await tester.pump();
        HomeDashboardContent content() => tester.widget<HomeDashboardContent>(
          find.byType(HomeDashboardContent),
        );
        double lessonProgress() => tester
            .widget<AppProgressBar>(
              find.descendant(
                of: find.byType(HeroDuring),
                matching: find.byType(AppProgressBar),
              ),
            )
            .value;
        Future<void> showHome({required bool visible}) async {
          enabled.value = visible;
          await tester.pump();
          await tester.pump();
        }

        final initial = content();
        final initialProgress = lessonProgress();
        verify(community.getTopTopics).called(1);
        await showHome(visible: false);
        expect(content(), same(initial));
        now = DateTime(2026, 9, 1, 11, 22, 55);
        await showHome(visible: true);
        expect(content(), same(initial));
        await tester.pump(const Duration(milliseconds: 4999));
        expect(content(), same(initial));
        now = DateTime(2026, 9, 1, 11, 23);
        await tester.pump(const Duration(milliseconds: 1));
        expect(content().now, now);
        expect(lessonProgress(), greaterThan(initialProgress));

        await showHome(visible: false);
        now = DateTime(2026, 9, 1, 11, 25, 30);
        await showHome(visible: true);
        expect(content().now, now);
        expect(lessonProgress(), closeTo(45.5 / 90, .00001));
        verifyNever(community.getTopTopics);

        await showHome(visible: false);
        now = DateTime(2026, 9, 2, 0, 0, 15);
        verifyNever(community.getTopTopics);
        await showHome(visible: true);
        verify(community.getTopTopics).called(1);
        expect(content().now, now);
        expect(content().selectedDay, DateTime(2026, 9, 2));
        final chosenDay = DateTime(2026, 9, 7);
        content().onSelectedDay(chosenDay);
        await tester.pump();
        await showHome(visible: false);
        now = DateTime(2026, 9, 3);
        await showHome(visible: true);
        expect(content().selectedDay, chosenDay);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      });
    },
  );
}
