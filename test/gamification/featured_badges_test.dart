import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gamification_repository/gamification_repository.dart';
import 'package:rtu_mirea_app/gamification/cubit/featured_badges_cubit.dart';
import 'package:rtu_mirea_app/gamification/view/featured_badge.dart';
import 'package:rtu_mirea_app/profile/widgets/ninja_path/badge_details_sheet.dart';

import '../helpers/pump_app.dart';

const _badge = GamificationBadge(
  id: 'streak_100',
  name: 'Красная комета',
  category: 'Активность',
  description: '100 активных дней подряд',
  emoji: '',
  rarity: 'legendary',
  isEarned: true,
  progress: 1,
);
const _summary = GamificationBadgeSummary(
  id: 'streak_100',
  name: 'Красная комета',
  emoji: '',
  rarity: 'legendary',
);

void main() {
  test(
    'deduplicates visible lookups and drops another session’s response',
    () async {
      final lookups = <List<String>>[];
      final requested = Completer<void>();
      final response = Completer<Map<String, GamificationBadgeSummary>>();
      final viewer = StreamController<String?>.broadcast(sync: true);
      final cubit =
          FeaturedBadgesCubit(
              viewerId: 'old-viewer',
              viewerChanges: viewer.stream,
              lookup: (ids) {
                lookups.add(ids.toList());
                requested.complete();
                return response.future;
              },
              save: (_) async => null,
            )
            ..request('first')
            ..request('second')
            ..request('first');
      await requested.future;
      expect(lookups, [
        ['first', 'second'],
      ]);
      viewer.add('new-viewer');
      response.complete({'first': _summary});
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.viewerId, 'new-viewer');
      expect(cubit.state.badges, isEmpty);
      await cubit.close();
      await viewer.close();
    },
  );

  testWidgets(
    'only earned badges can be equipped and failed saves can be retried',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final saves = <String?>[];
      var fail = true;
      final cubit = FeaturedBadgesCubit(
        viewerId: 'me',
        lookup: (_) async => {},
        save: (id) async {
          saves.add(id);
          if (fail) throw Exception('network unavailable');
          return id == null ? null : _summary;
        },
      );
      await tester.pumpApp(
        BlocProvider.value(
          value: cubit,
          child: Scaffold(
            body: Builder(
              builder: (context) => Column(
                children: [
                  const FeaturedBadgeMark(userId: 'me'),
                  TextButton(
                    onPressed: () => showBadgeDetails(context, _badge),
                    child: const Text('earned'),
                  ),
                  TextButton(
                    onPressed: () => showBadgeDetails(
                      context,
                      _badge.copyWith(isEarned: false, progress: .5),
                    ),
                    child: const Text('locked'),
                  ),
                ],
              ),
            ),
          ),
        ),
        size: const Size(390, 844),
      );
      await tester.tap(find.text('locked'));
      await tester.pumpAndSettle();
      expect(find.text('50%'), findsOneWidget);
      expect(find.text('Показать в профиле'), findsNothing);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('earned'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Показать в профиле'));
      await tester.pumpAndSettle();
      expect(
        find.text('Не удалось сохранить значок. Попробуй ещё раз.'),
        findsOneWidget,
      );
      expect(cubit.state.ownBadge, isNull);
      fail = false;
      await tester.tap(find.text('Показать в профиле'));
      await tester.pumpAndSettle();
      expect(cubit.state.ownBadge, _summary);
      expect(
        find.bySemanticsLabel('Красная комета, Легендарный'),
        findsOneWidget,
      );
      await tester.tap(find.text('earned'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Снять с витрины'));
      await tester.pumpAndSettle();
      expect(cubit.state.ownBadge, isNull);
      expect(saves, ['streak_100', 'streak_100', null]);
      expect(tester.takeException(), isNull);
      await cubit.close();
      semantics.dispose();
    },
  );
}
