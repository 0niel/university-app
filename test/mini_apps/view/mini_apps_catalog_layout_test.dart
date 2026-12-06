import 'package:app_ui/app_ui.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mini_apps_repository/mini_apps_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rtu_mirea_app/l10n/l10n.dart';
import 'package:rtu_mirea_app/mini_apps/cubit/mini_apps_catalog_cubit.dart';
import 'package:rtu_mirea_app/mini_apps/view/mini_apps_page.dart';

import '../../gallery/gallery_fonts.dart';

class _Catalog extends MockCubit<MiniAppsCatalogState>
    implements MiniAppsCatalogCubit {}

void main() {
  setUpAll(loadGalleryFonts);

  const longName = 'Свободные аудитории для самостоятельной подготовки';
  const recent = MiniApp(id: 'recent', slug: 'recent', name: longName);
  late _Catalog catalog;

  setUp(() {
    catalog = _Catalog();
    when(() => catalog.state).thenReturn(
      MiniAppsCatalogState(
        status: MiniAppsCatalogStatus.populated,
        apps: List.generate(
          12,
          (index) => MiniApp(
            id: '$index',
            slug: 'app-$index',
            name: 'Приложение $index',
            iconEmoji: '',
            launchCount: index == 0 ? 124 : 0,
            ratingCount: index == 0 ? 7 : 0,
            ratingAvg: index == 0 ? 4.7 : 0,
            description: index == 1
                ? ''
                : 'Задания и сроки сдачи по курсу $index',
          ),
        ),
        recents: const [
          recent,
          MiniApp(id: 'next', slug: 'next', name: 'Следующий сервис'),
        ],
        myApps: const [
          MiniApp(
            id: 'own',
            slug: 'own',
            name: longName,
            status: MiniAppStatus.pendingReview,
          ),
        ],
      ),
    );
    when(
      () => catalog.categoryChanged(MiniAppCategory.other),
    ).thenAnswer((_) async {});
  });

  Future<void> pump(
    WidgetTester tester,
    double width,
    double scale, {
    double height = 900,
  }) async {
    tester.view
      ..physicalSize = Size(width, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<MiniAppsCatalogCubit>.value(
            value: catalog,
            child: const MiniAppsView(),
          ),
        ),
        GoRoute(
          path: '/services/apps/submit',
          builder: (_, _) => const Scaffold(body: Text('Editor opened')),
        ),
        GoRoute(
          path: '/services/apps/recent/run',
          builder: (_, _) => const Scaffold(body: Text('Recent opened')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.darkTheme,
        locale: const Locale('ru'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: true,
            padding: const EdgeInsets.only(top: 24, bottom: 34),
          ),
          child: child!,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      220,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
  }

  for (final width in [320.0, 390.0, 768.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets(
        'catalog sections remain reachable at width=$width text=$scale',
        (tester) async {
          await pump(tester, width, scale);
          final l10n = tester.element(find.byType(MiniAppsView)).l10n;
          expect(find.text(l10n.miniAppsTitle).hitTestable(), findsOneWidget);
          expect(
            find.byTooltip(l10n.miniAppsSearch).hitTestable(),
            findsOneWidget,
          );
          expect(find.text(l10n.miniAppsSubtitle(12)), findsNothing);
          expect(find.byType(AppFab), findsNothing);
          expect(
            find.byKey(const ValueKey('mini-apps-categories')),
            findsNothing,
          );
          final first = find.byKey(const ValueKey('catalog-0'));
          final second = find.byKey(const ValueKey('catalog-1'));
          final third = find.byKey(const ValueKey('catalog-2'));
          expect(first.hitTestable(), findsOneWidget);
          final firstApp = catalog.state.apps.first;
          final description = firstApp.description;
          final detail = find.descendant(
            of: first,
            matching: find.text(description),
          );
          final title = find.descendant(
            of: first,
            matching: find.text(firstApp.name),
          );
          expect(detail, findsOneWidget);
          final secondTexts = tester.widgetList<Text>(
            find.descendant(of: second, matching: find.byType(Text)),
          );
          expect(secondTexts.map((text) => text.data), [
            catalog.state.apps[1].name,
            '—',
            l10n.miniAppsLaunches(0),
          ]);
          expect(
            find.descendant(of: first, matching: find.text('4.7')),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: first,
              matching: find.text(l10n.miniAppsLaunches(124)),
            ),
            findsOneWidget,
          );
          final name = RegExp.escape(firstApp.name);
          final accessibleLabel = RegExp(
            '$name[\\s\\S]*${RegExp.escape(description)}',
          );
          expect(find.bySemanticsLabel(accessibleLabel), findsOneWidget);
          final a = tester.getRect(first);
          final b = tester.getRect(second);
          final c = tester.getRect(third);
          expect(tester.getTopLeft(detail).dx, tester.getTopLeft(title).dx);
          expect(
            tester.getRect(detail).top,
            greaterThanOrEqualTo(tester.getRect(title).bottom),
          );
          if (width <= 390 || scale == 2) {
            expect(find.byType(PageView), findsNothing);
            expect(b.left, a.left);
            expect(b.top, greaterThanOrEqualTo(a.bottom));
            expect(c.top, greaterThanOrEqualTo(b.bottom));
          } else {
            expect(find.byType(PageView), findsOneWidget);
            expect(b.top, lessThan(a.bottom));
            expect(a.top, lessThan(b.bottom));
            expect(a.right, lessThanOrEqualTo(b.left));
            expect(c.top, greaterThanOrEqualTo(a.bottom));
            expect(c.left, a.left);
          }
          expect(tester.takeException(), isNull);

          final recent = find.byKey(const ValueKey('recent-recent'));
          await reveal(tester, recent);
          expect(recent.hitTestable(), findsOneWidget);
          final category = find.text(l10n.miniAppsCategoryOther);
          await reveal(tester, category);
          await tester.tap(category);
          verify(
            () => catalog.categoryChanged(MiniAppCategory.other),
          ).called(1);

          final owned = find.byKey(const ValueKey('owned-own'));
          await reveal(tester, owned);
          expect(
            find.descendant(
              of: owned,
              matching: find.text(l10n.miniAppsStatusPending),
            ),
            findsOneWidget,
          );

          final sort = find.byKey(const ValueKey('mini-apps-sort-button'));
          final create = find.byKey(const ValueKey('mini-apps-create-button'));
          await reveal(tester, sort);
          expect(
            find.descendant(
              of: sort,
              matching: find.text(l10n.miniAppsSortPopular),
            ),
            findsOneWidget,
          );
          expect(
            tester.getRect(sort).overlaps(tester.getRect(create)),
            isFalse,
          );
          await reveal(tester, create);
          expect(create.hitTestable(), findsOneWidget);
          expect(tester.getRect(create).bottom, lessThanOrEqualTo(900 - 34));

          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('short landscape viewport prioritizes the catalog', (
    tester,
  ) async {
    final landscapeState = catalog.state.copyWith(myApps: const []);
    when(() => catalog.state).thenReturn(landscapeState);
    await pump(tester, 844, 1, height: 390);
    final recent = find.byKey(const ValueKey('recent-recent'));
    final lastOnPage = find.byKey(const ValueKey('catalog-5'));
    final firstCard = find.byKey(const ValueKey('catalog-0'));
    expect(firstCard.hitTestable(), findsOneWidget);
    expect(tester.getRect(firstCard).bottom, lessThan(390 - 34));
    final catalogEnd = tester.getRect(lastOnPage).bottom;
    await reveal(tester, recent);
    expect(recent.hitTestable(), findsOneWidget);
    final catalogScroll = tester.widget<CustomScrollView>(
      find.byType(CustomScrollView),
    );
    expect(
      catalogScroll.controller!.offset + tester.getRect(recent).top,
      greaterThanOrEqualTo(catalogEnd),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('inline create opens editor without covering catalog cards', (
    tester,
  ) async {
    await pump(tester, 320, 2);
    final create = find.byKey(const ValueKey('mini-apps-create-button'));
    await reveal(tester, create);
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('Editor opened'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('recent cards retain full names for accessibility and open app', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pump(tester, 320, 2);
    final card = find.byKey(const ValueKey('recent-recent'));
    await reveal(tester, card);
    final name = find.descendant(of: card, matching: find.byType(Text));
    expect(tester.widget<Text>(name.first).data, isNotEmpty);
    expect(tester.getSemantics(card).label, contains(longName));
    final names = tester
        .widgetList<Text>(name)
        .where((text) => text.data == longName);
    expect(names.single.maxLines, 2);
    expect(names.single.overflow, TextOverflow.ellipsis);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('Recent opened'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });
}
