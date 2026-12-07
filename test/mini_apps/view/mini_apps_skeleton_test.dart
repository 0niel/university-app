import 'package:app_ui/app_ui.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mini_apps_repository/mini_apps_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/mini_apps/cubit/mini_app_stats_cubit.dart';
import 'package:rtu_mirea_app/mini_apps/cubit/mini_apps_catalog_cubit.dart';
import 'package:rtu_mirea_app/mini_apps/cubit/mini_apps_moderation_cubit.dart';
import 'package:rtu_mirea_app/mini_apps/view/mini_app_runner_skeleton.dart';
import 'package:rtu_mirea_app/mini_apps/view/mini_app_stats_page.dart';
import 'package:rtu_mirea_app/mini_apps/view/mini_apps_moderation_page.dart';
import 'package:rtu_mirea_app/mini_apps/view/mini_apps_page.dart';
import 'package:rtu_mirea_app/mini_apps/widgets/widgets.dart';

class MockMiniAppsCatalogCubit extends MockCubit<MiniAppsCatalogState>
    implements MiniAppsCatalogCubit {}

class MockMiniAppsModerationCubit extends MockCubit<MiniAppsModerationState>
    implements MiniAppsModerationCubit {}

class MockMiniAppStatsCubit extends MockCubit<MiniAppStatsState>
    implements MiniAppStatsCubit {}

Widget _wrap(
  Widget child, {
  double textScale = 1,
  bool reduceMotion = false,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? AppTheme.darkTheme,
    locale: const Locale('ru'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
        accessibleNavigation: reduceMotion,
      ),
      child: child!,
    ),
    home: child,
  );
}

void main() {
  setUpAll(() => registerFallbackValue(MiniAppSort.popular));

  testWidgets('runner cold load announces one localized live region', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(const MiniAppRunnerSkeleton()));

    final finder = find.bySemanticsLabel('Загрузка');
    expect(finder, findsOneWidget);
    expect(tester.getSemantics(finder).flagsCollection.isLiveRegion, isTrue);
    semantics.dispose();
  });

  group('MiniAppsView loading skeleton', () {
    late MiniAppsCatalogCubit cubit;

    setUp(() {
      cubit = MockMiniAppsCatalogCubit();
      when(() => cubit.state).thenReturn(
        const MiniAppsCatalogState(status: MiniAppsCatalogStatus.loading),
      );
    });

    testWidgets('shows skeleton and no spinner on cold load', (tester) async {
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(NinjaSkeleton), findsWidgets);
      final first = tester.getRect(
        find.byKey(const ValueKey('catalog-placeholder-0-0')),
      );
      final second = tester.getRect(
        find.byKey(const ValueKey('catalog-placeholder-0-1')),
      );
      final third = tester.getRect(
        find.byKey(const ValueKey('catalog-placeholder-1-0')),
      );
      final tile = find.byKey(const ValueKey('catalog-placeholder-0-0'));
      final linesAndIcon = find.descendant(
        of: tile,
        matching: find.byType(NinjaSkeleton),
      );
      expect(linesAndIcon, findsNWidgets(4));
      expect(
        tester.getSize(linesAndIcon.first),
        const Size.square(AppControlSize.buttonMedium),
      );
      final icon = tester.getRect(linesAndIcon.first);
      final description = tester.getRect(linesAndIcon.at(2));
      final metrics = tester.getRect(linesAndIcon.last);
      final title = tester.getRect(linesAndIcon.at(1));
      expect(description.left, icon.right + AppSpacing.md);
      expect(description.left, title.left);
      expect(description.top, title.bottom + AppSpacing.xxs);
      expect(metrics.left, title.left);
      expect(metrics.top, description.bottom + AppSpacing.xxs);
      expect(first.left, AppSpacing.screen);
      final recentList = find.descendant(
        of: find.byKey(const ValueKey('catalog-loading')),
        matching: find.byType(SingleChildScrollView),
      );
      final recentShapes = find.descendant(
        of: recentList,
        matching: find.byType(NinjaSkeleton),
      );
      final recentIcon = tester.getCenter(recentShapes.first);
      expect(tester.getCenter(recentShapes.at(1)).dx, recentIcon.dx);
      expect(tester.getCenter(recentShapes.at(2)).dx, recentIcon.dx);
      expect(first.top, second.top);
      expect(second.left, greaterThan(first.left));
      expect(third.top, greaterThan(first.top));
      expect(find.byType(MiniAppCardSkeleton), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('fits a compact screen with large text', (tester) async {
      tester.view.physicalSize = const Size(320, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          textScale: 2,
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('catalog-placeholder-0-1')),
        findsNothing,
      );
      final first = tester.getRect(
        find.byKey(const ValueKey('catalog-placeholder-0-0')),
      );
      final next = tester.getRect(
        find.byKey(const ValueKey('catalog-placeholder-1-0')),
      );
      final linesAndIcon = find.descendant(
        of: find.byKey(const ValueKey('catalog-placeholder-0-0')),
        matching: find.byType(NinjaSkeleton),
      );
      final icon = tester.getRect(linesAndIcon.first);
      final title = tester.getRect(linesAndIcon.at(1));
      final description = tester.getRect(linesAndIcon.at(2));
      expect(description.left, title.left);
      expect(description.left, icon.right + AppSpacing.md);
      expect(description.top, title.bottom + AppSpacing.xxs);
      expect(first.left, next.left);
      expect(next.top, greaterThanOrEqualTo(first.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('short screens load only the first three rows', (tester) async {
      tester.view.physicalSize = const Size(750, 380);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          reduceMotion: true,
        ),
      );
      final loading = find.byKey(const ValueKey('catalog-loading'));
      expect(
        find.descendant(of: loading, matching: find.byType(ListView)),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('catalog-placeholder-2-0')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('catalog-placeholder-3-0')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('MiniAppsView sorting', () {
    late MiniAppsCatalogCubit cubit;

    setUp(() {
      cubit = MockMiniAppsCatalogCubit();
      when(() => cubit.state).thenReturn(
        const MiniAppsCatalogState(status: MiniAppsCatalogStatus.populated),
      );
      when(() => cubit.sortChanged(any())).thenAnswer((_) async {});
    });

    testWidgets('uses one compact sort action instead of catalog tabs', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(NinjaSegmented<MiniAppSort>), findsNothing);
      final sortAction = find.byKey(const ValueKey('mini-apps-sort-button'));
      expect(sortAction, findsOneWidget);
      expect(tester.getRect(sortAction).height, greaterThanOrEqualTo(44));

      expect(find.text('Популярные'), findsOneWidget);

      await tester.tap(sortAction);
      await tester.pumpAndSettle();
      final popover = find.byType(AppPopover);
      expect(popover, findsOneWidget);
      expect(tester.widget<AppPopover>(popover).semanticLabel, 'Сортировка');
      final options = find.descendant(
        of: popover,
        matching: find.byType(AppRadioRow),
      );
      expect(options, findsNWidgets(MiniAppSort.values.length));
      expect(
        tester
            .widgetList<AppRadioRow>(options)
            .singleWhere((row) => row.selected)
            .title,
        'Популярные',
      );

      await tester.tap(find.text('Топ'));
      await tester.pumpAndSettle();
      expect(popover, findsNothing);
      verify(() => cubit.sortChanged(MiniAppSort.top)).called(1);
    });

    testWidgets('recent icon and label share one accessible launch target', (
      tester,
    ) async {
      const app = MiniApp(
        id: 'recent',
        slug: 'recent',
        name: 'Отзывы о парах',
        ratingAvg: 4.8,
        ratingCount: 12,
        launchCount: 345,
      );
      when(() => cubit.state).thenReturn(
        const MiniAppsCatalogState(
          status: MiniAppsCatalogStatus.populated,
          apps: [app],
          recents: [app],
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          theme: AppTheme.lightTheme,
        ),
      );
      await tester.pump();

      final target = find.byKey(const ValueKey('recent-recent'));
      await tester.ensureVisible(target);
      final icon = find.descendant(
        of: target,
        matching: find.byType(MiniAppIconTile),
      );
      final name = find.descendant(of: target, matching: find.text(app.name));
      expect(tester.widget<Text>(name).maxLines, 2);
      expect(
        tester.renderObject<RenderParagraph>(name).didExceedMaxLines,
        isFalse,
      );
      expect(tester.getSize(icon).width, AppControlSize.buttonLarge);
      expect(tester.getRect(icon).bottom, lessThan(tester.getRect(name).top));
      expect(
        tester.getCenter(icon).dx,
        closeTo(tester.getCenter(name).dx, .01),
      );
      expect(tester.getSemantics(target).label, contains(app.name));
      expect(tester.getSemantics(target).label, contains('Рейтинг: 4.8'));
      expect(tester.getSemantics(target).label, contains('345 запусков'));
      expect(
        find.descendant(of: target, matching: find.text('345 запусков')),
        findsOneWidget,
      );
      expect(tester.getRect(target).width, greaterThanOrEqualTo(44));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets(
    'search filters stay available while scrolling the portrait results',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = MockMiniAppsCatalogCubit();
      when(() => cubit.state).thenReturn(
        MiniAppsCatalogState(
          status: MiniAppsCatalogStatus.populated,
          isSearching: true,
          apps: List.generate(
            30,
            (i) => MiniApp(id: '$i', slug: 'app-$i', name: 'App $i'),
          ),
        ),
      );
      when(
        () => cubit.categoryChanged(MiniAppCategory.other),
      ).thenAnswer((_) async {});
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pumpAndSettle();
      final categories = find.byKey(const ValueKey('mini-apps-categories'));
      final initialCategoriesTop = tester.getTopLeft(categories).dy;
      await tester.drag(categories, const Offset(-1000, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Другое'));
      verify(() => cubit.categoryChanged(MiniAppCategory.other)).called(1);
      expect(find.byType(PageView), findsNothing);
      final last = find.byKey(const ValueKey('catalog-29'));
      expect(last, findsNothing);
      final scrollable = find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(last, 260, scrollable: scrollable);
      await tester.pumpAndSettle();
      expect(last.hitTestable(), findsOneWidget);
      expect(
        find.byKey(const ValueKey('catalog-0')).hitTestable(),
        findsNothing,
      );
      expect(find.byType(AppSearchField).hitTestable(), findsOneWidget);
      expect(categories.hitTestable(), findsOneWidget);
      expect(
        tester.getTopLeft(categories).dy,
        lessThanOrEqualTo(initialCategoriesTop),
      );
      expect(tester.takeException(), isNull);
    },
  );

  group('MiniAppsView empty states', () {
    late MiniAppsCatalogCubit cubit;

    setUp(() {
      cubit = MockMiniAppsCatalogCubit();
      when(() => cubit.queryChanged(any())).thenAnswer((_) async {});
      when(() => cubit.categoryChanged(any())).thenAnswer((_) async {});
      when(() => cubit.resetFilters()).thenAnswer((_) async {});
    });

    testWidgets('an empty catalog offers a real create action', (tester) async {
      when(() => cubit.state).thenReturn(
        const MiniAppsCatalogState(status: MiniAppsCatalogStatus.populated),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(find.text('Мини-аппов пока нет'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(NinjaEmptyState),
          matching: find.text('Создать'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('owned apps remain visible without a false empty state', (
      tester,
    ) async {
      const mine = MiniApp(id: 'mine', slug: 'mine', name: 'Мой апп');
      when(() => cubit.state).thenReturn(
        const MiniAppsCatalogState(
          status: MiniAppsCatalogStatus.populated,
          myApps: [mine],
        ),
      );

      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('owned-mine')), findsOneWidget);
      expect(find.text('Мой апп'), findsOneWidget);
      expect(find.byType(NinjaEmptyState), findsNothing);
      expect(find.text('Ничего не нашлось'), findsNothing);
      expect(find.text('Сбросить фильтр'), findsNothing);
    });

    testWidgets(
      'owned apps matching active filters prevent a false empty state',
      (tester) async {
        const matching = MiniApp(
          id: 'notes',
          slug: 'notes',
          name: 'Конспекты',
          category: MiniAppCategory.study,
        );
        const other = MiniApp(
          id: 'other',
          slug: 'other',
          name: 'Другой сервис',
          category: MiniAppCategory.campus,
        );
        when(() => cubit.state).thenReturn(
          const MiniAppsCatalogState(
            status: MiniAppsCatalogStatus.populated,
            query: 'КОНСПЕКТ',
            category: MiniAppCategory.study,
            myApps: [matching, other],
          ),
        );
        await tester.pumpWidget(
          _wrap(
            BlocProvider<MiniAppsCatalogCubit>.value(
              value: cubit,
              child: const MiniAppsView(),
            ),
            reduceMotion: true,
          ),
        );
        await tester.pump();

        expect(find.byKey(const ValueKey('owned-notes')), findsOneWidget);
        expect(find.byKey(const ValueKey('owned-other')), findsNothing);
        expect(find.byType(MiniAppCard), findsOneWidget);
        expect(find.byType(NinjaEmptyState), findsNothing);
        expect(find.text('Ничего не нашлось'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('unmatched owned apps leave one real reset action', (
      tester,
    ) async {
      const mine = MiniApp(id: 'mine', slug: 'mine', name: 'Мой апп');
      when(() => cubit.state).thenReturn(
        const MiniAppsCatalogState(
          status: MiniAppsCatalogStatus.populated,
          query: 'Неизвестный сервис',
          category: MiniAppCategory.social,
          myApps: [mine],
        ),
      );
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsCatalogCubit>.value(
            value: cubit,
            child: const MiniAppsView(),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(find.text('Ничего не нашлось'), findsOneWidget);
      expect(find.byType(MiniAppCard), findsNothing);
      expect(find.byKey(const ValueKey('owned-mine')), findsNothing);
      expect(find.text('Сбросить фильтр'), findsOneWidget);
      await tester.ensureVisible(find.text('Сбросить фильтр'));
      await tester.pump();
      await tester.tap(find.text('Сбросить фильтр'));
      await tester.pump();

      verify(() => cubit.resetFilters()).called(1);
      verifyNever(() => cubit.categoryChanged(any()));
      verifyNever(() => cubit.queryChanged(any()));
    });
  });

  group('MiniAppsModerationView loading skeleton', () {
    late MiniAppsModerationCubit cubit;

    setUp(() {
      cubit = MockMiniAppsModerationCubit();
      when(() => cubit.state).thenReturn(
        const MiniAppsModerationState(
          status: MiniAppsModerationStatus.loading,
        ),
      );
    });

    testWidgets('shows skeleton and no spinner on cold load', (tester) async {
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsModerationCubit>.value(
            value: cubit,
            child: const MiniAppsModerationView(),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(NinjaSkeleton), findsWidgets);
      expect(find.byType(MiniAppCardSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('an empty queue offers a refresh action', (tester) async {
      when(() => cubit.state).thenReturn(
        const MiniAppsModerationState(
          status: MiniAppsModerationStatus.populated,
        ),
      );
      when(() => cubit.load()).thenAnswer((_) async {});

      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppsModerationCubit>.value(
            value: cubit,
            child: const MiniAppsModerationView(),
          ),
          reduceMotion: true,
        ),
      );
      await tester.pump();

      expect(find.text('Очередь пуста'), findsOneWidget);
      await tester.tap(find.text('Обновить данные'));
      verify(() => cubit.load()).called(1);
    });
  });

  group('MiniAppStatsView loading skeleton', () {
    late MiniAppStatsCubit cubit;

    const app = MiniApp(id: 'app-1', slug: 'demo', name: 'Demo');

    setUp(() {
      cubit = MockMiniAppStatsCubit();
      when(() => cubit.state).thenReturn(
        const MiniAppStatsState(status: MiniAppStatsStatus.loading),
      );
    });

    testWidgets('shows skeleton and no spinner on cold load', (tester) async {
      await tester.pumpWidget(
        _wrap(
          BlocProvider<MiniAppStatsCubit>.value(
            value: cubit,
            child: const MiniAppStatsView(app: app),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(NinjaSkeleton), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });
}
